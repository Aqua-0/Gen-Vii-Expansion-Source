"""Typed expansion rows keyed by target index. Unedited rows come from retail."""
import struct,json
from pathlib import Path
from functools import lru_cache

@lru_cache
def teaching():
    groups=json.loads((Path(__file__).resolve().parents[1]/'data/moves/teaching.json').read_text(encoding='utf-8'))
    return [(key,off,groups[key]) for key,off in [('tm',0),('special_tutor',16),('bp_tutor',20)]]

def unpack_teaching(data):
    bits=bytearray(data)
    result={}
    for key,off,moves in teaching():
        result[key]=[]
        for n,move in enumerate(moves):
            pos=off+n//8
            mask=1<<(n%8)
            if bits[pos]&mask:
                result[key].append(move)
                bits[pos]^=mask
    result['other_fields_40_82']={str(i+40):v for i,v in enumerate(bits) if v}
    return result

def pack_teaching(row):
    bits=bytearray(43)
    for i,v in row['other_fields_40_82'].items():
        if not 40<=int(i)<=82:
            raise ValueError('Invalid extension offset')
        bits[int(i)-40]=v
    for key,off,moves in teaching():
        allowed=set(row[key])
        if allowed.difference(moves):
            raise ValueError(f'Unknown {key} move ID')
        for n,move in enumerate(moves):
            pos=off+n//8
            mask=1<<(n%8)
            if bits[pos]&mask:
                raise ValueError('Conflicting teaching bit')
            if move in allowed:
                bits[pos]|=mask
    return bytes(bits)

from .garc import records,pack
MOVE='type quality category power accuracy pp priority hits inflict inflict_chance inflict_count turn_min turn_max crit_stage flinch effect_sequence recoil self_heal target stat1 stat2 stat3 stages1 stages2 stages3 chance1 chance2 chance3 field30 field32 flags'.split()
MOVE_FMT='<6BbBH6BHbb4B3b3BHI I'
PERSONAL='hp attack defense speed sp_attack sp_defense type1 type2 catch_rate evolution_stage ev_yield item1 item2 item3 gender hatch_cycles friendship growth egg_group1 egg_group2 ability1 ability2 hidden_ability escape_rate form_index sprite_index form_count color base_exp height weight'.split()
PERSONAL_FMT='<10B4H10B2H2B3H'
def fields(k,b):
    if k=='011':
        row=dict(zip(MOVE,struct.unpack(MOVE_FMT,b),strict=True))
        hits=row.pop('hits')
        row.update(hit_min=hits&15,hit_max=hits>>4)
        return row
    if k=='017':
        row=dict(zip(PERSONAL,struct.unpack_from(PERSONAL_FMT,b),strict=True))
        for i,f in enumerate(('ability1','ability2','hidden_ability')):
            row[f]+=((b[83]>>i)&1)<<8
        row.update(unpack_teaching(b[40:83]),extra_flags=b[83]&0xf8)
        return row
    if k=='012':
        ref,n=struct.unpack_from('<HH',b)
        return dict(reference=ref,moves=list(struct.unpack_from(f'<{n}H',b,4)))
    if k=='013':
        return dict(move_level=list(struct.iter_unpack('<HH',b[:-4])))
    if k in ('014','015'):
        fmt='<HHHBB' if k=='014' else '<4H'
        rows=list(struct.iter_unpack(fmt,b))
        while rows and not any(rows[-1]):
            rows.pop()
        return dict(routes=rows)
    if k=='018':
        return dict(family=struct.unpack('<H',b)[0])
    if k=='019':
        return dict(price=struct.unpack_from('<H',b)[0],parameters=list(b[2:]))
    raise KeyError(k)

def encode(k,r):
    if k=='011':
        lo,hi=r['hit_min'],r['hit_max']
        if not 0<=lo<=15 or not 0<=hi<=15:
            raise ValueError('Invalid hit count')
        return struct.pack(MOVE_FMT,*(lo+16*hi if f=='hits' else r[f] for f in MOVE))
    if k=='017':
        r=r.copy()
        flags=r['extra_flags']
        if flags&7:
            raise ValueError('Invalid personal extension')
        for i,f in enumerate(('ability1','ability2','hidden_ability')):
            if not 0<=r[f]<512:
                raise ValueError('Ability outside nine-bit range')
            flags|=(r[f]>>8)<<i
            r[f]&=255
        return struct.pack(PERSONAL_FMT,*(r[f] for f in PERSONAL))+pack_teaching(r)+bytes([flags])
    if k=='012':
        return struct.pack('<HH',r['reference'],len(r['moves']))+b''.join(struct.pack('<H',m) for m in r['moves'])
    if k=='013':
        return b''.join(struct.pack('<HH',*pair) for pair in r['move_level'])+b'\xff'*4
    if k in ('014','015'):
        fmt,n=('<HHHBB',64) if k=='014' else ('<4H',16)
        data=b''.join(struct.pack(fmt,*t) for t in r['routes'])
        if len(data)>n:
            raise ValueError('Too many routes')
        return data.ljust(n,b'\0')
    if k=='018':
        return struct.pack('<H',r['family'])
    if k=='019':
        return struct.pack('<H',r['price'])+bytes(r['parameters'])
    raise KeyError(k)

def split(k,b):
    a=records(b,'moves' if k=='011' else 'personal' if k in ('017','018') else 'flat')
    if k in ('020','103'):
        return [v for byte in a[0] for v in ([byte] if k=='020' else [byte&15,byte>>4])]
    return a

def generate(k,b,spec,mapping):
    old=split(k,b)
    if k in ('020','103'):
        values=old+spec['append']
        if k=='103':
            if any(not 0<=v<16 for v in values) or len(values)%2:
                raise ValueError('Invalid field bag categories')
            values=[a+16*b for a,b in zip(values[::2],values[1::2])]
        return pack([bytes(values)],4)
    out=[]
    for i in range(spec['count']):
        j=mapping[i] if k in ('013','014','015','017') else (i-218 if i>=1026 else None if i>=808 else i) if k=='012' else i if i<len(old) else None
        change=spec['changes'].get(str(i))
        if change is None and j is not None:
            out.append(old[j])
        else:
            row=fields(k,old[j]) if j is not None else {}
            row.update(change)
            out.append(encode(k,row))
    if k in ('017','018'):
        out.append(b''.join(out))
    if k=='011':
        n=len(out)
        out=[struct.pack(f'<2sH{n+1}I',b'WD',n,*[8+4*n+40*i for i in range(n+1)])+b''.join(out)]
    return pack(out,4)
