"""3DS tiled RGB5A1 icons and ETC1A4 portraits. Preserve the original wrappers."""
from functools import lru_cache
from struct import iter_unpack, pack

from PIL import Image

from . import lz11

MODIFIERS = ((2, 8), (5, 17), (9, 29), (13, 42), (18, 60),
             (24, 80), (33, 106), (47, 183))


def clamp(v):
    return max(0, min(255, v))


def palette(base, table):
    a, b = MODIFIERS[table]
    return [tuple(clamp(c+d) for c in base) for d in (a, b, -a, -b)]


@lru_cache(maxsize=4096)
def decode_block(block):
    # ETC1 stores selectors in two bit planes, both in column-major order.
    alpha = int.from_bytes(block[:8], 'little')
    bits = int.from_bytes(block[8:], 'little')
    colors = [(bits >> s) & 255 for s in (56, 48, 40)]
    if bits & (1 << 33):
        first = [v >> 3 for v in colors]
        second = [v + ((c & 7) ^ 4) - 4 for v, c in zip(first, colors)]
        bases = [[(v << 3) | (v >> 2) for v in group] for group in (first, second)]
    else:
        bases = [[((v >> shift) & 15)*17 for v in colors] for shift in (4, 0)]
    palettes = [palette(base, bits >> shift & 7) for base, shift in zip(bases, (37, 34))]
    result = bytearray()
    for y in range(4):
        for x in range(4):
            i = 4*x+y
            group = (y if bits >> 32 & 1 else x)//2
            selector = (bits >> i & 1) | ((bits >> (15+i)) & 2)
            result.extend(palettes[group][selector])
            result.append((alpha >> (4*i) & 15)*17)
    return bytes(result)


def fit_half(pixels, indices):
    visible = [i for i in indices if pixels[i][3] >= 9]
    if not visible:
        return 0, (0, 0, 0), 0, 0
    base = tuple(round(sum(pixels[i][c] for i in visible)/(17*len(visible))) for c in range(3))
    best = None
    for table in range(8):
        choices = palette([c*17 for c in base], table)
        error = selectors = 0
        for i in visible:
            r, g, b, a = pixels[i]
            score, sel = min(((r-u)**2 + (g-v)**2 + (b-w)**2, j)
                             for j, (u, v, w) in enumerate(choices))
            error += a*score
            off = (i%4)*4 + i//4
            selectors |= ((sel & 1) | ((sel >> 1) << 16)) << off
        candidate = error, base, table, selectors
        if best is None or candidate < best:
            best = candidate
    return best


@lru_cache(maxsize=4096)
def encode_block(raw):
    # Individual mode, trying both split directions and all modifier tables.
    pixels = list(iter_unpack('4B', raw))
    alpha = sum(((a+8)//17) << (4*((i%4)*4+i//4)) for i, (*_, a) in enumerate(pixels))
    candidates = []
    for flip in (0, 1):
        halves = [fit_half(pixels, [i for i in range(16) if (i >> (1+2*flip)) & 1 == side])
                  for side in (0, 1)]
        (ea, a, ta, sa), (eb, b, tb, sb) = halves
        bits = (flip << 32) | (ta << 37) | (tb << 34) | sa | sb
        for u, v, shift in zip(a, b, (56, 48, 40)):
            bits |= (16*u+v) << shift
        candidates.append((ea+eb, bits))
    return pack('<QQ', alpha, min(candidates)[1])


def blocks():
    for tile_y in range(0, 128, 8):
        for tile_x in range(0, 128, 8):
            for y in (tile_y, tile_y+4):
                for x in (tile_x, tile_x+4):
                    yield x, y


@lru_cache(maxsize=2)
def positions(kind):
    # BFLIM rotates the stored surface. Pelago uses native row order.
    width = 32 if kind == '062' else 64
    coords = []
    for i in range(2048):
        x = (i//64 % (width//8))*8 + (i&1) + (i>>1 & 2) + (i>>2 & 4)
        y = i//(width*8)*8 + (i>>1 & 1) + (i>>2 & 2) + (i>>3 & 4)
        coords.append((y, 31-x) if kind == '062' else (x, y))
    return coords


def decode(kind, original):
    b = lz11.decompress(original)
    if kind == '244':
        image = Image.new('RGBA', (128, 128))
        for off, (x, y) in enumerate(blocks(), 8):
            block = decode_block(b[off*16:off*16+16])
            image.paste(Image.frombytes('RGBA', (4, 4), block), (x, y))
        return image
    image = Image.new('RGBA', (64, 32))
    raw = b[:4096] if kind == '062' else b[128:]
    for xy, (v,) in zip(positions(kind), iter_unpack('<H', raw), strict=True):
        image.putpixel(xy, tuple((v >> s & 31)*255//31 for s in (11, 6, 1)) + (255*(v&1),))
    return image


def encode(kind, member, image):
    if image.size != ((128, 128) if kind == '244' else (64, 32)):
        raise ValueError('Unexpected image dimensions for a'+kind)
    if kind == '244':
        raw = b''.join(encode_block(image.crop((x,y,x+4,y+4)).tobytes()) for x,y in blocks())
    else:
        raw = bytearray()
        for xy in positions(kind):
            r, g, blue, a = image.getpixel(xy)
            value = ((r>>3)<<11 | (g>>3)<<6 | (blue>>3)<<1 | (a>>7))
            raw.extend(pack('<H',value))
    if kind == '062':
        # Rotated RGB5A1 BFLIM with the same footer as a retail party icon.
        footer = bytes.fromhex('464c494dfffe1400000102072810000001000000696d616710000000400020008000070400100000')
        return lz11.compress(bytes(raw)+footer)
    if kind == '244':
        name, fmt = f'pokecap_exp_{member}.tga', 0x2b
    elif kind == '257':
        name, fmt = f'poke_icon_uniform_{member}.tga', 0x17
    else:
        raise ValueError(kind)
    header = pack('<II8sIII12x64s4H', 0x15041213,1,b'texture',len(raw)+104,
                  0xffffffff,len(raw),name.encode(),*image.size,fmt,1)
    return lz11.compress(header + b'\xff'*16 + raw)
