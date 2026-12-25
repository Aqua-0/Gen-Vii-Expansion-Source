"""Link each USUM patch at its own address. Only allocated ELF payloads are copied."""
import hashlib, struct, subprocess, tempfile
from pathlib import Path

import json
ROOT=Path(__file__).resolve().parents[1]
def sha(data):
    return hashlib.sha256(data).hexdigest()

def sections(path):
    b=path.read_bytes()
    if b[:6]!=b'\x7fELF\x01\x01' or struct.unpack_from('<H',b,18)[0]!=40:
        raise ValueError('Expected little-endian ARM ELF32')
    start=struct.unpack_from('<I',b,32)[0]
    stride,count=struct.unpack_from('<HH',b,46)
    for i in range(count):
        _,kind,flags,addr,off,size=struct.unpack_from('<6I',b,start+stride*i)
        if kind==1 and flags&2 and size:
            yield addr,b[off:off+size]

DEFAULT_PROFILE = ROOT/'profiles/um10'

def assemble(src, profile=None, target=None):
    script = src.with_suffix('.ld')
    includes = []
    if profile is not None:
        script = profile / script.relative_to(ROOT)
        if target is not None:
            includes = [profile / (target + '.inc')]
    with tempfile.TemporaryDirectory() as tmp:
        obj=Path(tmp)/'patch.o'
        elf=Path(tmp)/'patch.elf'
        subprocess.run(['arm-none-eabi-as','-mcpu=mpcore','-I',ROOT,'-I',src.parent,'-o',obj,*includes,src],check=True)
        subprocess.run(['arm-none-eabi-ld','-T',script,'-o',elf,obj],check=True)
        return list(sections(elf))

def units(target,original):
    plan=json.loads((ROOT/'link/plan.json').read_text(encoding='utf-8'))
    for entry in plan[target]:
        condition=entry.get('when')
        if condition=='thin' and original:
            continue
        if condition not in (None,'thin'):
            raise ValueError(condition)
        yield ROOT/(entry['path']+'.S')

def apply(b,src,profile=None,target=None,base=0):
    for addr,data in assemble(src,profile,target):
        addr -= base
        if addr<0 or addr+len(data)>len(b):
            raise ValueError((src,hex(addr),len(data)))
        b[addr:addr+len(data)]=data

def patch_units(b, target, original, profile=DEFAULT_PROFILE):
    bases = json.loads((profile/'target.json').read_text(encoding='utf-8'))['bases']
    for src in units(target,original):
        key = src.relative_to(ROOT).with_suffix('').as_posix()
        # Only virtual addresses need a base subtraction. Direct file offsets
        # such as the outline block already point into the output buffer.
        apply(b,src,profile,target,int(bases.get(key,'0'),16))
