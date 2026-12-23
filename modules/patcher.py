"""UM 1.0 module patch sites. All addresses are CRO file offsets."""
import hashlib,json,struct,tempfile
from pathlib import Path
from engine.assembler import apply,ROOT
from engine.cro import expand_verified_source

from .bag.sites import BAG
from .photo import sites as photo
from .storage import sites as storage
SITES={'Bag': BAG, **photo.SITES, **storage.SITES}

def build_module(name,source):
    if name=='Bag':
        spec=json.loads((ROOT/'modules/bag/layout.json').read_text(encoding='utf-8'))
        source=expand_verified_source(source,spec)[0]
    b=bytearray(source)
    if name=='Bag':
        for unit in ('gimmighoul_coins','reins_of_unity'):
            apply(b,ROOT/'modules/bag'/(unit+'.S'))
    with tempfile.TemporaryDirectory() as td:
        src=Path(td)/'sites.S'
        src.write_text('.syntax unified\n.arm\n'+''.join(
            f'.section .p{i:x},"ax"\n {op}\n' for i,op in SITES[name].items()))
        src.with_suffix('.ld').write_text('SECTIONS {\n'+''.join(
            f'.p{i:x} 0x{i:x} : {{ *(.p{i:x}) }}\n' for i in SITES[name])+'}\n')
        apply(b,src)
    if name!='Bag':
        # The original Status patch used a longer header region.
        code,size,data,length,meta=struct.unpack_from('<5I',b,0xb0)
        regions=[(128,0x138 if name=='Status' else 256),(code,size),(meta,data-meta),(data,length)]
        for i,(start,n) in enumerate(regions):
            b[32*i:32*i+32]=hashlib.sha256(b[start:start+n]).digest()
    return b
