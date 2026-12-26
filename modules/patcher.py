"""Patch each module using its revision-specific offsets. All addresses are CRO file offsets."""
import hashlib,json,struct,tempfile
from pathlib import Path
from engine.assembler import apply,ROOT,DEFAULT_PROFILE
from engine.cro import expand_verified_source

from .bag.sites import bag_sites
from .photo import sites as photo
from .storage import sites as storage
SITES={'Bag': bag_sites(0x15e00), **photo.SITES, **storage.SITES}

def build_module(name, source, profile=DEFAULT_PROFILE):
    sites = SITES[name]
    if profile != DEFAULT_PROFILE:
        changes = json.loads((profile/'modules/sites.json').read_text(encoding='utf-8'))[name]
        if name == 'Bag':
            # The updated Bag code extends into the old coin handler slot.
            sites = bag_sites(0x15e40)
        offsets = {int(k, 16): int(v, 16) for k, v in changes.items()}
        sites = {offsets.get(i, i): op for i, op in sites.items()}

    if name=='Bag':
        folder = (ROOT if profile == DEFAULT_PROFILE else profile)/'modules'
        spec=json.loads((folder/'bag/layout.json').read_text(encoding='utf-8'))
        source=expand_verified_source(source,spec)[0]
    b=bytearray(source)
    if name=='Bag':
        for unit in ('gimmighoul_coins','reins_of_unity','training'):
            layout = profile if profile != DEFAULT_PROFILE and unit != 'reins_of_unity' else None
            apply(b, ROOT/'modules/bag'/(unit+'.S'), layout)
    with tempfile.TemporaryDirectory() as td:
        src=Path(td)/'sites.S'
        src.write_text('.syntax unified\n.arm\n'+''.join(
            f'.section .p{i:x},"ax"\n {op}\n' for i,op in sites.items()))
        src.with_suffix('.ld').write_text('SECTIONS {\n'+''.join(
            f'.p{i:x} 0x{i:x} : {{ *(.p{i:x}) }}\n' for i in sites)+'}\n')
        apply(b,src)
    if name!='Bag':
        # The original Status patch used a longer header region.
        code,size,data,length,meta=struct.unpack_from('<5I',b,0xb0)
        regions=[(128,0x138 if name=='Status' else 256),(code,size),(meta,data-meta),(data,length)]
        for i,(start,n) in enumerate(regions):
            b[32*i:32*i+32]=hashlib.sha256(b[start:start+n]).digest()
    return b
