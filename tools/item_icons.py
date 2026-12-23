"""Regenerate the 80 a061 replacement members with python -m tools.item_icons."""
import csv
import io
import struct
from pathlib import Path

from PIL import Image
from . import lz11

ROOT = Path(__file__).resolve().parents[1] / 'data/item_icons'
# Retail 32x32 BFLIM footer, RGB5A1, orientation 4, 128-byte alignment.
FOOTER = bytes.fromhex(
    '464c494dfffe1400000102072808000001000000'
    '696d616710000000200020008000070400080000'
)


def canvas(row):
    data = (ROOT / row['path']).read_bytes()
    icon = Image.open(io.BytesIO(data)).convert('RGBA')
    icon = icon.crop(icon.getbbox())
    if row['max_side']:
        side = int(row['max_side'])
        icon.thumbnail((side, side), Image.Resampling.NEAREST)
    if max(icon.size) > 24 or not icon.getbbox():
        raise ValueError('Invalid image size for ' + row['name'])
    out = Image.new('RGBA', (32, 32))
    out.paste(icon, ((32-icon.width)//2, (32-icon.height)//2))
    return out


def encode(image):
    # Reverse the display rotation, then interleave x/y bits in each 8x8 tile.
    raw = bytearray(2048)
    for y in range(32):
        for x in range(32):
            r, g, b, a = image.getpixel((y, 31-x))
            if a < 128:
                continue
            tile = (y//8)*4 + x//8
            offset = sum(((x >> i & 1) + 2*(y >> i & 1)) << (2*i) for i in range(3))
            color = (r >> 3) << 11 | (g >> 3) << 6 | (b >> 3) << 1 | 1
            struct.pack_into('<H', raw, 2*(tile*64 + offset), color)
    return lz11.compress(bytes(raw) + FOOTER)


def compile_icons():
    with (ROOT/'manifest.csv').open(encoding='utf-8') as f:
        rows = list(csv.DictReader(f))
    if [int(r['member']) for r in rows] != list(range(769, 849)):
        raise ValueError('Expected all 80 item icons in a061 order')
    for row in rows:
        yield encode(canvas(row))


if __name__ == '__main__':
    print(len(list(compile_icons())), 'icons compiled from PNG')
