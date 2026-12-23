"""Export editable HOME expansion groups using their original a094 layout."""
import argparse
import csv
import shutil
import zipfile
from pathlib import Path
from .models import PARTS

ROOT = Path(__file__).resolve().parents[1]


def export(source, target, archive=None):
    with (ROOT/'data/models/groups.csv').open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        fields = reader.fieldnames
        # The expansion roster includes form zero and gender zero as explicit IDs.
        groups = [row for row in reader if row['form'] != '']
    if len(groups) != 355 or len({row['folder'] for row in groups}) != len(groups):
        raise ValueError('Check expansion roster')
    target.mkdir(parents=True)
    with (target/'groups.csv').open('w', encoding='utf-8-sig', newline='') as f:
        writer = csv.DictWriter(f, fields)
        writer.writeheader()
        writer.writerows(groups)
    for row in groups:
        folder = Path(row['folder'])
        (target/folder).mkdir(parents=True)
        for i, label in enumerate(PARTS, 1):
            part = folder/f'{i:02}-{label}.pc'
            shutil.copyfile(source/part, target/part)
    shutil.copyfile(source/'index.bin', target/'index.bin')
    if archive:
        with zipfile.ZipFile(archive, 'x', zipfile.ZIP_DEFLATED, compresslevel=1) as z:
            for path in sorted(target.rglob('*')):
                if path.is_file():
                    z.write(path, 'expansion-models/'+path.relative_to(target).as_posix())


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('target', type=Path)
    parser.add_argument('--archive', type=Path)
    args = parser.parse_args()
    export(args.source, args.target, args.archive)
