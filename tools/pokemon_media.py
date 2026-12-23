"""Compile native Pokémon archives directly from the PNG and PCM sources."""
import argparse
import csv
import hashlib
from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path


from PIL import Image

from . import pokemon_audio as audio, pokemon_textures as textures

ROOT = Path(__file__).resolve().parents[1]
MEDIA = ROOT/'data/pokemon_media'


def records():
    icons = [(i, 0) for i in range(808, 1026)]
    with (ROOT/'executable/icons/forms.csv').open(encoding='utf-8') as f:
        for row in csv.DictReader(f):
            assert int(row['member']) == 1154+len(icons)
            icons.append((int(row['species']), int(row['form'])))
    for i, (species, form) in enumerate(icons):
        name = f'{species:04}-{form:02}'
        for kind, folder, member in (
                ('062', 'icons', 1154+i), ('257', 'pelago', 1154+i),
                ('244', 'portraits', 2341+2*i), ('244', 'shiny', 2342+2*i)):
            yield f'a{kind}/{member}', f'{folder}/{name}.png', name
    clips = [[f'{s:04}-00'] for s in range(808, 1026)] + [[] for _ in range(70)]
    with (ROOT/'executable/audio/cries.csv').open(encoding='utf-8') as f:
        for row in csv.DictReader(f):
            clip = int(row['clip'])
            if clip != 32768:
                clips[clip].append(f"{int(row['species']):04}-{int(row['form']):02}")
    for i, names in enumerate(clips):
        name = names[0] if names else f'unmapped-{5334+i}'
        yield f'a073/{5334+i}', f'cries/{name}.wav', '|'.join(names)


def compile_one(job):
    key, name, folder = job
    try:
        path = folder/name
        if name.endswith('.wav'):
            recipe = json.loads((folder/'dsp'/(path.stem+'.json')).read_text(encoding='utf-8'))
            return audio.encode(recipe, audio.read_wav(path.read_bytes()))
        with Image.open(path) as im:
            return textures.encode(key[1:4],int(key.split('/')[1]),im.convert('RGBA'))
    except Exception as exc:
        raise ValueError(f'{name} ({key}): {exc}') from exc


def members(kind, start, folder=MEDIA):
    if kind == '073':
        yield audio.sequence(json.loads((folder/'sequence.json').read_text(encoding='utf-8')))
        start += 1
    jobs = [(k,n,folder) for k,n,_ in records() if k.startswith('a'+kind+'/')]
    if not jobs or any(key != f'a{kind}/{i}' for i,(key,_,_) in enumerate(jobs,start)):
        raise ValueError('Incorrect retail boundary or order for a'+kind)
    with ProcessPoolExecutor(max_workers=6) as pool:
        yield from pool.map(compile_one,jobs,chunksize=8)


def manifest():
    with (MEDIA/'manifest.csv').open('w',newline='') as f:
        writer = csv.writer(f,lineterminator='\n')
        writer.writerow(['member','path','species-form','source_sha256'])
        for key,name,aliases in records():
            writer.writerow([key,name,aliases,hashlib.sha256((MEDIA/name).read_bytes()).hexdigest()])


def main():
    from archives.resources import generate, ASSETS
    from build import verified_input, sha
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['compile','check'])
    parser.add_argument('--retail', type=Path, required=True)
    parser.add_argument('--archive', choices=ASSETS, action='append')
    args = parser.parse_args()
    profile = ROOT/'profiles/um10/checks.json'
    checks = json.loads(profile.read_text(encoding='utf-8'))
    for kind in args.archive or ASSETS:
        key = 'RomFS/a/'+'/'.join(kind)
        ref = checks[key]
        source = verified_input(args.retail/key, ref['um10'], key)
        digest = sha(generate(kind,source))
        print(key, digest, flush=True)
        if digest != ref['home_sha']:
            if args.action == 'check':
                raise SystemExit('Output differs from the project pin for '+key)
            ref['home_sha'] = digest
    if args.action == 'compile':
        manifest()
        tmp = profile.with_suffix('.tmp')
        tmp.write_text(json.dumps(checks,indent=2)+'\n')
        tmp.replace(profile)


if __name__ == '__main__':
    main()
