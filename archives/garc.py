import struct
def number(b, off):
    return struct.unpack_from('<I', b, off)[0]

def unpack(b):
    data = number(b, 16)
    header = number(b, 4)
    count = struct.unpack_from('<H', b, header+8)[0]
    fat = header+12+4*count
    if b[:4] != b'CRAG' or b[fat:fat+4] != b'BTAF':
        raise ValueError('Unsupported archive')
    out = []
    for i in range(count):
        mask, start, end, n = struct.unpack_from('<4I', b, fat+12+16*i)
        if mask != 1 or not start+n <= end <= len(b)-data:
            raise ValueError('Expected a flat member')
        out.append(b[data+start:data+start+n])
    return out

def pack(rows, align):
    n = len(rows)
    data = 72+20*n
    sizes = [len(r) for r in rows]
    padded = [s+(-s % align) for s in sizes]
    total = sum(padded)
    b = bytearray(struct.pack('<4sIHH6I', b'CRAG',36,0xfeff,0x600,4,data,
                              data+total,max(padded),max(sizes),align))
    b.extend(struct.pack('<4sIHH', b'OTAF',12+4*n,n,0xffff))
    for i in range(n):
        b.extend(struct.pack('<I',16*i))
    b.extend(struct.pack('<4sII', b'BTAF',12+16*n,n))
    pos = 0
    for s,p in zip(sizes,padded):
        b.extend(struct.pack('<4I',1,pos,pos+p,s))
        pos += p
    b.extend(struct.pack('<4sII',b'BMIF',12,total))
    for row,p in zip(rows,padded):
        b.extend(row)
        b.extend(b'\xff'*(p-len(row)))
    return bytes(b)

def records(b, kind):
    rows = unpack(b)
    if kind == 'personal':
        if rows.pop() != b''.join(rows):
            raise ValueError('Invalid personal aggregate')
    if kind == 'moves':
        m, = rows
        tag,n = struct.unpack_from('<2sH',m)
        offsets = struct.unpack_from(f'<{n+1}I',m,4)
        if tag != b'WD' or list(offsets) != list(range(8+4*n,len(m)+1,40)) or offsets[-1]!=len(m):
            raise ValueError('Unexpected move table')
        rows = [m[i:i+40] for i in offsets[:-1]]
    return rows

