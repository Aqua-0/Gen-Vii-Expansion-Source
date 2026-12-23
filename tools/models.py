"""Stream the expansion model GARC to and from native, decompressed PC bundles."""
import shutil
import argparse
import csv
import hashlib
import struct
import tempfile
import zipfile
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from . import lz11

COUNT = 13744
DATA = 72 + COUNT*20
PARTS = ('model', 'normal', 'shiny', 'textures', 'motion-1', 'motion-2',
         'motion-3', 'motion-4', 'metadata')


def digest(b):
    return hashlib.sha256(b).hexdigest()


def file_hash(path):
    with path.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()


def names(index):
    for species, row in enumerate(struct.iter_unpack('<HBB', index[:4104]), 1):
        start, count, flags = row
        for offset in range(count):
            for part, label in enumerate(PARTS):
                yield 1+(start+offset)*9+part, f'{species:04}/{offset:02}/{part+1:02}-{label}.pc'


def extract_one(job):
    source, folder, pos, size, key, name = job
    with source.open('rb') as stream:
        stream.seek(pos)
        raw = stream.read(size)
    plain = lz11.decompress(raw) if key else raw
    target = folder/name
    target.parent.mkdir(exist_ok=True, parents=True)
    target.write_bytes(plain)
    return key, name, len(plain), digest(plain), digest(raw)


def extract(source, folder):
    with source.open('rb') as f:
        head = f.read(DATA)
        if (len(head) != DATA or head[:4] != b'CRAG' or
                struct.unpack_from('<II', head, 16) != (DATA, source.stat().st_size) or
                struct.unpack_from('<H', head, 44)[0] != COUNT):
            raise ValueError('Expected an expanded model archive')
        index = f.read(7406)
        folder.mkdir(parents=True)
        shutil.copyfile(Path(__file__).resolve().parents[1]/'data/models/groups.csv', folder/'groups.csv')
        paths = {0:'index.bin', **dict(names(index))}
        if set(paths) != set(range(COUNT)):
            raise ValueError('Unexpected species index')
        jobs = []
        with zipfile.ZipFile(folder/'compression-cache.zip','w',allowZip64=True) as cache:
            for i in range(COUNT):
                mask, start, end, size = struct.unpack_from('<4I',head,60+4*COUNT+16*i)
                if mask != 1 or end-start != ((size+3)&~3):
                    raise ValueError(i)
                f.seek(DATA+start)
                cache.writestr(zipfile.ZipInfo(str(i)),f.read(size))
                jobs.append((source,folder,DATA+start,size,i,paths[i]))
    with (folder/'members.csv').open('w',newline='') as out, ProcessPoolExecutor(max_workers=6) as pool:
        writer = csv.writer(out,lineterminator='\n')
        writer.writerow(['member','path','size','sha256','compressed_sha256'])
        for row in pool.map(extract_one,jobs,chunksize=12):
            writer.writerow(row)
            if row[0]%1000==0:
                print(row[0],flush=True)


def assemble(folder, target, expansion=None):
    """Write only one member at a time. Recompress edited bundles on demand."""
    from contextlib import nullcontext
    cache = folder/'compression-cache.zip'
    with (folder/'members.csv').open(newline='') as f:
        records = list(csv.DictReader(f))
    if len(records) != COUNT:
        raise ValueError('Incomplete model manifest')
    expected = {0:'index.bin', **dict(names((folder/'index.bin').read_bytes()))}
    overrides = set()
    if expansion is not None:
        roster = Path(__file__).resolve().parents[1]/'data/models/groups.csv'
        with roster.open(encoding='utf-8-sig', newline='') as f:
            for row in csv.DictReader(f):
                if row['form'] != '':
                    overrides.update(range(int(row['first_member']), int(row['last_member'])+1))
        missing = next((expected[i] for i in sorted(overrides) if not (expansion/expected[i]).is_file()), None)
        if missing:
            raise ValueError(f'Missing expansion bundle {missing} under {expansion}')
    def members():
        with (zipfile.ZipFile(cache) if cache.exists() else nullcontext()) as cached:
            for i, row in enumerate(records):
                if int(row['member']) != i or expected.get(i) != row['path']:
                    raise ValueError(f'Unexpected member order at {i}')
                root = expansion if i in overrides else folder
                data = (root/row['path']).read_bytes()
                same = digest(data) == row['sha256']
                if not i:
                    if len(data) != 7406:
                        raise ValueError('Invalid model index size')
                    encoded = data
                elif same and cached:
                    encoded = cached.read(str(i))
                    if digest(encoded) != row['compressed_sha256']:
                        raise ValueError(f'Corrupt cache entry {i}')
                else:
                    encoded = lz11.compress(data)
                    if lz11.decompress(encoded) != data:
                        raise ValueError(f'Compression failure at {i}')
                yield encoded
    write_archive(target, members())


RETAIL_COUNT = 10549
RETAIL_DATA = 72 + RETAIL_COUNT * 20
RETAIL_SHA = '610f29fdbc47d2408e3704da5b1a6e908bff5bd82622010e4d2437af1c921117'


def cache_bundle(job):
    """Only recompress bundles whose source bytes changed."""
    path, cache = job
    plain = path.read_bytes()
    entry = cache / (digest(plain) + '.lz')
    if entry.exists():
        data = entry.read_bytes()
        if data[:32] == hashlib.sha256(data[32:]).digest():
            return entry
    raw = lz11.compress(plain)
    if lz11.decompress(raw) != plain:
        raise ValueError(f'Compression failed for {path.name}')
    with tempfile.NamedTemporaryFile(dir=cache, delete=False) as tmp:
        tmp.write(hashlib.sha256(raw).digest())
        tmp.write(raw)
    Path(tmp.name).replace(entry)
    return entry


def from_retail(source, target, expansion, cache):
    """Copy untouched game bundles directly and insert the editable PC files."""
    from collections import Counter
    import os
    if file_hash(source) != RETAIL_SHA:
        raise ValueError('Expected a clean Ultra Sun or Ultra Moon RomFS/a/0/9/4')
    index = (expansion/'index.bin').read_bytes()
    paths = dict(names(index))
    if len(index) != 7406 or set(paths) != set(range(1, COUNT)):
        raise ValueError('Invalid expansion model index')
    roster = Path(__file__).resolve().parents[1]/'data/models/groups.csv'
    retail = {}
    files = {}
    seen = Counter()
    with source.open('rb') as src:
        head = src.read(RETAIL_DATA)
        original = src.read(808*4)
        with roster.open(encoding='utf-8-sig', newline='') as f:
            for row in csv.DictReader(f):
                first = int(row['first_member'])
                species = int(row['species'])
                # Egg follows the last species in each version of the table.
                slot = 808 if species == 1026 else species
                if not row['form']:
                    start, count, _ = struct.unpack_from('<HBB', original, 4*(slot-1))
                    if seen[slot] >= count:
                        raise ValueError(f'Invalid retail model group for {species}')
                    group = start + seen[slot]
                    seen[slot] += 1
                for offset in range(9):
                    member = first + offset
                    path = paths[member]
                    if row['form']:
                        files[member] = expansion/path
                    else:
                        retail[member] = 1 + group*9 + offset
                        override = expansion/'overrides'/path
                        if override.is_file():
                            files[member] = override
        if sorted(retail.values()) != list(range(1, RETAIL_COUNT)):
            raise ValueError('Incomplete retail model mapping')
        for path in files.values():
            if not path.is_file():
                raise ValueError(f'Missing model bundle {path.relative_to(expansion)}')
        cache.mkdir(parents=True, exist_ok=True)
        packed = {}
        print('Preparing models. The first build compresses every added bundle.', flush=True)
        with ProcessPoolExecutor(max_workers=min(6, os.cpu_count() or 1)) as pool:
            jobs = ((path,cache) for path in files.values())
            for n, (member, entry) in enumerate(zip(files, pool.map(cache_bundle, jobs)), 1):
                packed[member] = entry
                if n % 100 == 0:
                    print(f'Model bundles {n}/{len(files)}', flush=True)

        def members():
            yield index
            for i in range(1, COUNT):
                if i in packed:
                    yield packed[i].read_bytes()[32:]
                else:
                    slot = 60 + RETAIL_COUNT*4 + retail[i]*16
                    _, start, _, size = struct.unpack_from('<4I', head, slot)
                    src.seek(RETAIL_DATA + start)
                    yield src.read(size)

        target.parent.mkdir(parents=True, exist_ok=True)
        write_archive(target, members())


def write_archive(target, members):
    header = bytearray(DATA)
    struct.pack_into('<4sIHH', header, 36, b'OTAF', 12+COUNT*4, COUNT, 0xffff)
    struct.pack_into('<4sII', header, 48+COUNT*4, b'BTAF', 12+COUNT*16, COUNT)
    maximum = 0
    with target.open('xb') as out:
        out.write(header)
        for i, encoded in enumerate(members):
            size = len(encoded)
            maximum = max(maximum, size)
            start = out.tell()-DATA
            out.write(encoded)
            out.write(b'\xff'*(-size%4))
            struct.pack_into('<I', header, 48+i*4, 16*i)
            struct.pack_into('<4I', header, 60+COUNT*4+i*16, 1, start, out.tell()-DATA, size)
        length = out.tell()
        struct.pack_into('<4sIHH6I', header, 0, b'CRAG',36,0xfeff,0x600,4,DATA,
                         length,(maximum+3)&~3,maximum,4)
        struct.pack_into('<4sII',header,DATA-12,b'BMIF',12,length-DATA)
        out.seek(0)
        out.write(header)


def pack(folder, target, expansion=None):
    if target.exists():
        raise FileExistsError(target)
    target.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=target.parent) as tmp:
        staged = Path(tmp)/'a094'
        assemble(folder, staged, expansion)
        staged.rename(target)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['extract','pack'])
    parser.add_argument('source', type=Path)
    parser.add_argument('target', type=Path)
    args = parser.parse_args()
    (extract if args.action == 'extract' else pack)(args.source, args.target)
