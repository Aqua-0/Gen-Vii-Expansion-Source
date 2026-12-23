"""Mono DSP ADPCM in the expansion's single-wave CWAR containers."""
import io
import struct
import wave


def clip(v):
    return max(-32768, min(32767, v))


def decode(b):
    if (b[:4], b[128:132], b[200], b[204:208], b[320:324]) != (
            b'CWAR', b'CWAV', 2, struct.pack('<I', 16000), b'DATA'):
        raise ValueError('Expected 16 kHz DSP CWAR')
    length = struct.unpack_from('<I', b, 212)[0]
    if len(b) != 352 + 8*((length+13)//14):
        raise ValueError('Incorrect DSP frame count')
    coef = struct.unpack_from('<16h', b, 252)
    pcm = []
    x = y = 0
    for pos in range(352, len(b), 8):
        header = b[pos]
        scale = 1 << (header & 15)
        i = 2*(header >> 4)
        for byte in b[pos+1:pos+8]:
            for n in (byte >> 4, byte & 15):
                delta = (n if n < 8 else n-16)*scale
                y, x = x, clip(delta + ((x*coef[i]+y*coef[i+1]+1024) >> 11))
                pcm.append(x)
    return struct.pack(f'<{length}h', *pcm[:length])


def wav(pcm):
    out = io.BytesIO()
    with wave.open(out, 'wb') as w:
        w.setparams((1, 2, 16000, 0, 'NONE', 'PCM'))
        w.writeframes(pcm)
    return out.getvalue()


def read_wav(data):
    with wave.open(io.BytesIO(data)) as w:
        if w.getparams()[:3] != (1, 2, 16000) or not w.getnframes():
            raise ValueError('Expected nonempty mono 16-bit 16000 Hz PCM WAV')
        raw = w.readframes(w.getnframes())
        if len(raw) != w.getnframes()*2:
            raise ValueError('Truncated WAV')
        return raw


def frame(samples, predictors, x, y):
    # Try all eight predictors using reconstructed history, as the game will.
    best = None
    for index, (a, b) in enumerate(predictors):
        u, v = x, y
        peak = 0
        for sample in samples:
            peak = max(peak, abs(sample - ((a*u+b*v+1024) >> 11)))
            u, v = sample, u
        start = max(0, min(12, peak.bit_length()-4))
        for shift in range(start, min(12, start+2)+1):
            u, v = x, y
            error = 0
            codes = bytearray(8)
            codes[0] = index*16 + shift
            for j, sample in enumerate(samples):
                pred = (a*u + b*v + 1024) >> 11
                q = max(-8, min(7, (sample-pred+(1 << shift)//2) >> shift))
                codes[1+j//2] |= (q & 15) << (4 if j%2 == 0 else 0)
                u, v = clip(pred + (q << shift)), u
                error += (sample-u)**2
            if best is None or error < best[0]:
                best = error, codes, u, v
    return best[1:]


def container(magic, version, kind, info, data):
    # NintendoWare two-section file, with offsets relative to file start.
    head = struct.pack('<4sHHIIH2x', magic, 0xfeff, 64, version, 64+len(info)+len(data), 2)
    head += struct.pack('<III', kind, 64, len(info))
    head += struct.pack('<III', kind+1, 64+len(info), len(data))
    return head.ljust(64, b'\0') + info + data


def sequence(spec):
    label = spec['label'].encode('ascii')
    commands = bytes(spec['commands'])
    if len(label)>31 or len(commands)>24:
        raise ValueError('Shared cry sequence exceeds the fixed section sizes')
    data = struct.pack('<4sI24s', b'DATA', 32, commands)
    labels = struct.pack('<4s7I32s', b'LABL', 64, 1, 0x5100, 12, 0x1f00, 0, len(label), label)
    return container(b'CSEQ', 0x01010000, 0x5000, data, labels)


def wrap(count, coef, frames, initial):
    info = struct.pack('<4s7I', b'INFO',128,2,16000,0,count,0,1)
    info += struct.pack('<7I16hH',0x7100,12,0x1f00,24,0x300,20,0,*coef,initial)
    data = struct.pack('<4sI24x', b'DATA',32+len(frames)) + frames
    wavefile = container(b'CWAV',0x02010100,0x7000,info.ljust(128,b'\0'),data)
    index = struct.pack('<4s5I8x',b'INFO',32,1,0x1f00,24,len(wavefile))
    payload = struct.pack('<4sI24x',b'FILE',32+len(wavefile)) + wavefile
    return container(b'CWAR',0x01000000,0x6800,index,payload)


def reconstruct(samples, coef, recipe):
    # For the supplied decoded PCM, invert prediction instead of quantizing
    # a second time. Only saturated and padding nibbles need special handling.
    scales = bytes.fromhex(recipe['predictor_scale'])
    if len(scales) != (len(samples)+13)//14:
        raise ValueError('Wrong number of DSP frame selectors')
    special = {int(k):v for k,v in recipe['special'].items()}
    frames = bytearray(8*len(scales))
    frames[::8] = scales
    x = y = 0
    for i in range(14*len(scales)):
        code = scales[i//14]
        j = (code>>4)*2
        pred = (coef[j]*x + coef[j+1]*y + 1024)>>11
        if i < len(samples):
            v = samples[i]
            nibble = special.get(i, ((v-pred)>>(code&15)) & 15)
            if clip(pred + (((nibble^8)-8) << (code&15))) != v:
                raise ValueError(f'Inconsistent DSP recipe at sample {i}')
            y, x = x, v
        else:
            nibble = special.get(i, 0)
        frames[(i//14)*8+1+(i%14)//2] |= nibble << (0 if i%2 else 4)
    return bytes(frames)


def encode(recipe, pcm):
    import hashlib
    count = len(pcm)//2
    if not count or len(pcm)%2:
        raise ValueError('Expected 16-bit samples')
    samples = struct.unpack(f'<{count}h', pcm)
    coef = recipe['coefficients'].copy()
    if hashlib.sha256(pcm).hexdigest() == recipe['pcm_sha256']:
        return wrap(count, coef, reconstruct(samples, coef, recipe), 0)
    # New PCM uses neutral, first and second order plus five trained predictors.
    coef[:6] = [0,0,2048,0,4096,-2048]
    predictors = list(zip(coef[::2], coef[1::2]))
    frames = bytearray()
    x = y = 0
    for start in range(0,count,14):
        payload, x, y = frame(samples[start:start+14], predictors, x, y)
        frames.extend(payload)
    return wrap(count,coef,bytes(frames),frames[0])
