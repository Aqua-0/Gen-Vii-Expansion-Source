"""Build HOME expansion files from clean Ultra Sun or Ultra Moon inputs."""
import argparse
import shutil
import subprocess
import json
import tempfile
from pathlib import Path

from engine.assembler import ROOT, patch_units, sha, DEFAULT_PROFILE
from engine.cro import expand_verified_source
from executable import tables

CODE = 'ExeFS/code.bin'
BATTLE = 'RomFS/Battle.cro'
PROFILES = ('um10', 'us10', 'um12', 'us12')
SCOPES = {'code': 1, 'battle': 1, 'pair': 2, 'modules': 8, 'garcs': 29, 'all': 39}


def config(profile):
    return json.loads((profile/'target.json').read_text(encoding='utf-8'))


def cro_profile(profile):
    # Both editions share the same CROs within a game revision.
    return profile.parent/config(profile).get('cro_profile', DEFAULT_PROFILE.name)


def pinned_files(profile):
    # Start with the 39 shared fingerprints. Edition-specific files replace
    # whole entries, so no output can accidentally inherit another code hash.
    base = profile.parent/config(profile).get('base_profile', profile.name)
    result = {}
    for folder in dict.fromkeys((DEFAULT_PROFILE, base, cro_profile(profile), profile)):
        for name, entry in json.loads((folder/'checks.json').read_text(encoding='utf-8')).items():
            result[name] = dict(entry, retail=entry[folder.name])
    return result


def verified_input(path, expected, name):
    data = path.read_bytes()
    if sha(data) != expected:
        raise ValueError(f'Expected clean {name} at {path}, got {sha(data)}')
    return data


def retail_code(dump):
    path = dump/CODE
    return path if path.exists() else path.with_name('.code.bin')


def check_layeredfs(retail, code, layout):
    # Luma installs the redirector after .text and the path after .rodata
    # (or .data if there is no room). Offsets are relative to code.bin.
    for segment, size in (('text', 0x130), ('rodata', 0x28), ('data', 0x28)):
        start = int(layout[segment], 16)
        end = start + size
        if end > len(code) or code[start:end] != retail[start:end]:
            raise ValueError(f'Patch overlaps LayeredFS {segment} space at {start:#x}')


def build_code(dump, original, profile, update_code=None, check=False):
    target = config(profile)
    checks = pinned_files(profile)[CODE]
    path = retail_code(dump)
    if update_code is not None:
        if 'base_profile' not in target:
            raise ValueError('--update-code requires a 1.2 profile')
        # A separate update must belong to the same game as the supplied dump.
        base = profile.parent/target['base_profile']
        verified_input(path, pinned_files(base)[CODE]['retail'], base.name+' '+CODE)
        path = update_code
    retail = verified_input(path, checks['retail'], profile.name+' '+CODE)
    # Training, evolution and preview routines occupy alignment gaps before the video tables.
    for start, end in ((0x24d10, 0x24e00), (0x2b3c0, 0x2b400), (0x319c0, 0x31a00)):
        if retail[start:end] != b'\xff' * (end - start):
            raise ValueError(f'Expected executable padding at {start:#x}')
    code = bytearray(retail)
    patch_units(code, 'code', original, profile)
    tables.install(code, ROOT/'executable', target['tables'])
    tables.install_mega_sources(code, dump/'RomFS', target['tables'])
    check_layeredfs(retail, code, target['layeredfs'])
    expected = checks['original' if original else 'home_sha']
    if check and sha(code) != expected:
        raise ValueError(f'{CODE} mismatch {sha(code)} expected {expected}')
    return code


def module_input(dump, profile, name, update_romfs, expected):
    if update_romfs is not None and 'base_profile' not in config(profile):
        raise ValueError('--update-romfs requires a 1.2 profile')
    folder = update_romfs if update_romfs is not None else dump/'RomFS'
    path = folder/Path(name).name
    if 'base_profile' in config(profile) and not path.is_file():
        raise ValueError(f'Missing {path}. Supply the extracted 1.2 RomFS with --update-romfs.')
    label = profile.name+' '+name
    if 'base_profile' in config(profile):
        label += ' from --update-romfs'
    return verified_input(path, expected, label)


def build_battle(dump, profile=DEFAULT_PROFILE, check=False, update_romfs=None):
    checks = pinned_files(profile)[BATTLE]
    source = module_input(dump, profile, BATTLE, update_romfs, checks['retail'])
    layout = cro_profile(profile)
    spec = json.loads((layout/'battle/layout.json').read_text(encoding='utf-8'))
    expanded, rec, _ = expand_verified_source(source, spec)
    if len(rec.writes) != config(layout)['relocations']:
        raise ValueError('Unexpected number of relocated fields')
    battle = bytearray(expanded)
    patch_units(battle, 'battle', False, layout)
    if check and sha(battle) != checks['home_sha']:
        raise ValueError(f'{BATTLE} mismatch {sha(battle)}')
    return battle


def build(dump, original=False, profile=DEFAULT_PROFILE, update_code=None, check=False, update_romfs=None):
    return build_overlay(dump, original, 'pair', profile, update_code, check, update_romfs)


def build_overlay(dump, original, scope, profile=DEFAULT_PROFILE, update_code=None,
                  check=False, update_romfs=None):
    if update_romfs is None and update_code is not None:
        root = update_code.parent
        for folder in ([root, root.parent] if root.name.lower() == "exefs" else [root]):
            if (folder/'RomFS/Battle.cro').is_file():
                update_romfs = folder/'RomFS'
                break
    checks = pinned_files(profile)
    result = {}
    if scope in ('code', 'pair', 'all'):
        result['code.bin'] = build_code(dump, original, profile, update_code, check)
    elif update_code is not None:
        raise ValueError('--update-code requires code, pair or all scope')
    if scope in ('battle', 'pair', 'all'):
        result['romfs/Battle.cro'] = build_battle(dump, profile, check, update_romfs)
    if scope in ('modules', 'all'):
        from modules.patcher import SITES, build_module
        for module in SITES:
            name = 'RomFS/'+module+'.cro'
            data = module_input(dump, profile, name, update_romfs, checks[name]['retail'])
            generated = build_module(module, data, cro_profile(profile))
            if check and sha(generated) != checks[name]['home_sha']:
                raise ValueError('Module output mismatch '+name+' '+sha(generated))
            result['romfs/'+module+'.cro'] = generated
    if scope in ('garcs', 'all'):
        from archives.resources import generate
        for name, ref in checks.items():
            if not name.startswith('RomFS/a/'):
                continue
            data = verified_input(dump/name, ref['retail'], profile.name+' '+name)
            generated = generate(name[-5::2], data)
            if check and sha(generated) != ref['home_sha']:
                raise ValueError('Archive output mismatch '+name+' '+sha(generated))
            result[name.lower()] = generated
    if len(result) != SCOPES[scope]:
        raise ValueError('Incomplete output set')
    return result


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('dump', type=Path)
    p.add_argument('--profile', choices=(*PROFILES, 'us'), default='um10',
                   help='Default um10. Use us10 for Ultra Sun.')
    p.add_argument('--update-code', type=Path,
                   help='Extracted 1.2 code.bin to use with a matching 1.0 dump')
    p.add_argument('--update-romfs', type=Path,
                   help='Extracted 1.2 RomFS directory containing Battle.cro and other modules')
    p.add_argument('--scope', choices=(*SCOPES, 'complete'), default='pair')
    p.add_argument('--models', type=Path, default=None,
                   help='Path to extracted HOME models for --scope complete')
    p.add_argument('--check', action='store_true', help='Compare the standard 39 outputs in scope to the unmodified template')
    p.add_argument('--original-outlines', action='store_true')
    p.add_argument('--expansion-models', type=Path, default=ROOT/'models',
                   help='Expansion model submodule for --scope complete')
    p.add_argument('--output', type=Path)
    args = p.parse_args()
    if args.scope != 'garcs':
        for name in ('arm-none-eabi-as', 'arm-none-eabi-ld'):
            if not shutil.which(name):
                p.error(f'Missing {name}. Install ARM GNU binutils and add its bin folder to PATH. See BUILD.md.')
    profile = ROOT/'profiles'/args.profile
    if 'alias' in config(profile):
        profile = profile.parent/config(profile)['alias']
    title = config(profile)['title']
    dest = args.output
    if dest and dest.exists():
        p.error('Use a fresh output directory')
    complete = args.scope == 'complete'
    if complete and args.models and not (args.models/'members.csv').is_file():
        p.error('Use --models to select the extracted model folder')
    if complete and not (args.expansion_models/'index.bin').is_file():
        p.error('Initialize the models submodule or use --expansion-models PATH')
    try:
        results = build_overlay(args.dump, args.original_outlines, 'all' if complete else args.scope,
                                profile, args.update_code, args.check, args.update_romfs)
    except (ValueError, OSError, subprocess.CalledProcessError, ImportError) as exc:
        p.error(str(exc))
    for key, data in results.items():
        print(key)
    if dest:
        dest.parent.mkdir(parents=True, exist_ok=True)
    if dest or complete:
        # The multi-gigabyte model pack is streamed into the same staging tree.
        with tempfile.TemporaryDirectory(dir=dest.parent if dest else None) as temp:
            stage = Path(temp)/'overlay'
            base = stage/'luma/titles'/title
            if complete:
                from tools.models import pack, from_retail
                target = base/'romfs/a/0/9/4'
                try:
                    if args.models:
                        pack(args.models, target, args.expansion_models)
                    else:
                        from_retail(args.dump/'RomFS/a/0/9/4', target, args.expansion_models,
                                    ROOT/'build/model-cache')
                except (ValueError, OSError) as exc:
                    p.error(str(exc))
            if dest:
                for key,data in results.items():
                    path = base/key
                    path.parent.mkdir(parents=True, exist_ok=True)
                    path.write_bytes(data)
                stage.rename(dest)
    print(profile.name, 'HOME', args.scope, len(results)+int(complete), 'files', 'written to '+str(dest) if dest else 'built in memory (use --output to save)')


if __name__ == '__main__':
    main()
