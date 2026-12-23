"""Resource table generation. Member indices are zero-based."""
import json,struct
from pathlib import Path
from .garc import pack,unpack,number
from .messages import decode_text_member,encode_text_member
from . import gameplay

DATA=Path(__file__).resolve().parents[1]/'data'
PATHS=json.loads(Path(__file__).with_name('paths.json').read_text(encoding='utf-8'))
GAME='011 012 013 014 015 017 018 019 020 103'.split()
ASSETS='061 062 073 088 244 257'.split()
def load(name):
    return json.loads((DATA/PATHS[name]).read_text(encoding='utf-8'))

def text(rows,spec):
    for key,delta in spec.items():
        i=int(key)
        base=decode_text_member(rows[i])
        lines=list(base.lines)
        flags=list(base.flags)
        for idx,(line,flag) in delta['changes'].items():
            j=int(idx)
            if j==len(lines):
                lines.append(line)
                flags.append(flag)
            else:
                lines[j],flags[j]=line,flag
        rows[i]=encode_text_member(lines,flags,align=delta['align'])

def refresh_rows(v):
    n=number(v,0)
    offsets=list(struct.unpack_from(f'<{n}I',v,4))+[len(v)]
    return [v[i:j] for i,j in zip(offsets,offsets[1:])]

def refresh(spec,rows):
    for key,values in spec.items():
        i=int(key)
        old=refresh_rows(rows[i])
        size={0:180,6:26,9:126}[i]
        n=len(values)
        head=struct.pack(f'<{n+1}I',n,*[4+4*n+size*j for j in range(n)])
        data=b''.join(old[v] if isinstance(v,int) else struct.pack(f'<{size//2}h',*v) for v in values)
        if len(data)!=n*size:
            raise ValueError('Refresh stride mismatch')
        rows[i]=head+data

def motion_tables(v):
    start,mid,last,end=struct.unpack_from('<4I',v,4)
    if v[:4]!=b'BD\x03\0' or start!=32 or end!=len(v):
        raise ValueError('Invalid motion container')
    return v[start:mid],v[mid:last],v[last:end]

def motion(source,spec):
    r,m,aux=motion_tables(source)
    old=[r[j:j+18] for j in range(0x650,0x650+1004*18,18)]
    index=spec['index']
    routes=struct.pack(f'<{len(index)}H',*index).ljust(0x900,b'\0')
    routes+=b''.join(old[v] if isinstance(v,int) else struct.pack('<18B',*v) for v in spec['routes'])
    old=[m[j:j+64] for j in range(8,len(m)-63,64)]
    info=m[:4]+struct.pack('<HH',len(spec['models']),64)
    info+=b''.join(old[v] if isinstance(v,int) else struct.pack('<16I',*v) for v in spec['models'])
    info+=bytes(-len(info)%32)
    mid=32+len(routes)
    last=mid+len(info)
    return struct.pack('<4s4I12x',source[:4],32,mid,last,last+len(aux))+routes+info+aux

MEDIA = ('062', '073', '244', '257')


def generate(k,source):
    if k in GAME:
        return gameplay.generate(k,source,load('a'+k),load('identity'))
    rows=unpack(source)
    if k in ASSETS:
        if k == '061':
            from tools.item_icons import compile_icons
            rows.extend(compile_icons())
        elif k == '088':
            from tools.sequences import members
            rows.extend(members())
        else:
            from tools.pokemon_media import members
            rows.extend(members(k, len(rows)))
        if len(rows) != load('assets')[k]:
            raise ValueError('Unexpected member count in a'+k)
    elif k.startswith('03'):
        text(rows,load('a'+k))
    elif k=='140':
        rows[0]=motion(rows[0],load('a140'))
    elif k=='278':
        spec=load('a278')
        refresh(spec,rows)
    elif k=='326':
        for boxes in load('a326'):
            rows.append(struct.pack('<162f',*(v for box in boxes for v in box)))
    elif k in ('277','330'):
        fmt='<4I' if k=='277' else '<6H'
        rows[0]+=b''.join(struct.pack(fmt,*row) for row in load('a'+k))
    else:
        raise KeyError(k)
    return pack(rows,128 if k=='330' else 4)
