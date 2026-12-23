"""Regenerate the gameplay directory from handlers and English message records."""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def normalize(name):
    return re.sub('[^a-z0-9]', '', name.lower())


def generate():
    messages = json.loads((ROOT / 'data/messages/en.json').read_text(encoding='utf8'))
    yield '# Battle mechanics\n'
    yield '[Abilities](#abilities) · [Moves](#moves) · [Animation phases](battle/animations/sequences.S) · [Build guide](BUILD.md)\n'
    yield 'IDs come from exact normalized English name matches. Shared mechanics and names without a match have no ID here. Each row points to source files. For table-only changes see [archive paths](archives/paths.json).\n'
    for folder, member in [('abilities', '101'), ('moves', '118')]:
        names = {normalize(name): (key, name.strip(chr(0)))
                 for key, (name, _) in messages[member]['changes'].items() if normalize(name)}
        yield f'## {folder.title()}\n'
        yield '| Mechanic | ID | Source |'
        yield '|---|---|---|'
        for entry in sorted((ROOT / 'battle' / folder).iterdir()):
            files = sorted(entry.rglob('*.S')) if entry.is_dir() else [entry]
            links = []
            for file in files:
                if file.suffix == '.S':
                    role = file.relative_to(entry).with_suffix('').as_posix() if entry.is_dir() else 'handler'
                    links.append(f'[{role.replace("_", " ")}]({file.relative_to(ROOT).as_posix()})')
            if links:
                key, title = names.get(normalize(entry.stem), ('', entry.stem.replace('_',' ').title()))
                yield f'| {title} | {key} | {" · ".join(links)} |'
        yield ''


if __name__ == '__main__':
    (ROOT / 'FEATURES.md').write_text('\n'.join(generate()), encoding='utf8')
