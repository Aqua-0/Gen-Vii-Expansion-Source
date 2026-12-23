"""Editable USUM SESD documents. Filenames are a088 members, not move IDs."""
import json
from pathlib import Path
from .sequence_codec.sesd import CmdReference, SESD

ROOT = Path(__file__).resolve().parents[1]
FOLDER = ROOT/'data/sequences'
REFERENCE = CmdReference(json.loads((ROOT/'tools/sequence_codec/USUMCommandReference.json').read_text(encoding='utf-8')))


def decode(data, name):
    return SESD.from_bytes(data, 'USUM', REFERENCE).get_json_dict_simple(name)


def compile_document(path):
    doc = json.loads(path.read_text(encoding='utf-8-sig'))
    if doc['Metadata']['Game'] != 'USUM':
        raise ValueError(f'Expected USUM sequence in {path}')
    try:
        data = SESD.from_dict(doc, 'USUM', REFERENCE).get_bseq()
        SESD.from_bytes(data, 'USUM', REFERENCE)
        return data
    except Exception as exc:
        raise ValueError(f'Cannot compile {path}: {exc}') from exc


def members():
    for i in range(1237, 1405):
        yield compile_document(FOLDER/f'{i}.json')


def library(path):
    import csv
    import zipfile
    ref = REFERENCE
    templates = {getattr(cmd, 'name', None) or ref.id_to_name(key):
                 {p.names[0]: p.default for p in ref.lookup_params(key)}
                 for key, cmd in ref.commands.items()}
    index = {}
    with (FOLDER/'index.csv').open(encoding='utf-8-sig', newline='') as rows, zipfile.ZipFile(path, 'x', zipfile.ZIP_DEFLATED) as out:
        for row in csv.DictReader(rows):
            number = row['member']
            name = number + '.json'
            index[number + '   ' + (row['move'] or 'Unnamed sequence')] = name
            out.write(FOLDER/name, name)
        out.writestr('index.json', json.dumps(index))
        out.writestr('commands.json', json.dumps(templates))


if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--library', type=Path, help='Write a new Sequence Studio library')
    args = parser.parse_args()
    print(sum(1 for _ in members()), 'USUM sequences compiled and parsed')
    if args.library:
        library(args.library)
