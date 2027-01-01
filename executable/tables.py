import struct
STOCK_TABLE_RECORD_SIZE = 0x10
STOCK_TABLE_RECORD_COUNT = 808
STOCK_FLIP_TABLE_SIZE = 0x1FE
FLIP_DELTA_BITSET_SIZE = 0x92
def build_flip_delta_bitset(stock_code: bytes, flip_offset: int) -> bytes:
    """Losslessly encode the retail right-facing icon arrays.

    Every retail right-facing result is either the corresponding normal icon
    member or that member plus one.  A bit indexed by the normal member is
    therefore sufficient to preserve the complete behavior.
    """

    # The icon records follow the original flip arrays and two bytes of padding.
    record_offset = flip_offset + 0x200
    flip_address = flip_offset + 0x100000
    table_end = record_offset + (
        STOCK_TABLE_RECORD_COUNT * STOCK_TABLE_RECORD_SIZE
    )
    if len(stock_code) < table_end:
        raise ValueError("code.bin is truncated before icon records")

    deltas: dict[int, int] = {}
    next_flip_pointer = flip_address
    for species in range(STOCK_TABLE_RECORD_COUNT):
        record = record_offset + species * STOCK_TABLE_RECORD_SIZE
        (
            male,
            female,
            form_pointer,
            flip_pointer,
            form_size,
            flip_size,
        ) = struct.unpack_from("<HHIIHH", stock_code, record)

        if flip_pointer == 0:
            if flip_size != 0:
                raise ValueError(
                    f"species {species}: null flip table has size {flip_size}"
                )
            continue
        if flip_pointer != next_flip_pointer:
            raise ValueError(
                f"species {species}: retail flip arrays are not contiguous "
                f"(expected 0x{next_flip_pointer:08x}, "
                f"found 0x{flip_pointer:08x})"
            )

        if form_size:
            if form_pointer == 0:
                raise ValueError(
                    f"species {species}: form table has a null pointer"
                )
            normal_offset = _rodata_pointer_to_raw(form_pointer)
            normal = struct.unpack_from(
                f"<{form_size}H", stock_code, normal_offset
            )
        else:
            normal = (male, female)

        if flip_size != len(normal):
            raise ValueError(
                f"species {species}: flip size {flip_size} does not match "
                f"normal result count {len(normal)}"
            )
        flip_offset = _rodata_pointer_to_raw(flip_pointer)
        flipped = struct.unpack_from(
            f"<{flip_size}H", stock_code, flip_offset
        )
        for normal_member, flipped_member in zip(normal, flipped):
            delta = flipped_member - normal_member
            if delta not in (0, 1):
                raise ValueError(
                    f"species {species}: flipped icon {flipped_member} is not "
                    f"normal member {normal_member} or normal+1"
                )
            previous = deltas.setdefault(normal_member, delta)
            if previous != delta:
                raise ValueError(
                    f"normal icon member {normal_member} has conflicting "
                    "retail flip deltas"
                )
        next_flip_pointer += flip_size * 2

    expected_end = (
        flip_address + STOCK_FLIP_TABLE_SIZE
    )
    if next_flip_pointer != expected_end:
        raise ValueError(
            "retail flip arrays do not occupy the pinned initialized block"
        )

    bitset = bytearray(FLIP_DELTA_BITSET_SIZE)
    for normal_member, delta in deltas.items():
        if normal_member >= FLIP_DELTA_BITSET_SIZE * 8:
            raise ValueError(
                f"normal icon member {normal_member} exceeds flip bitset"
            )
        if delta:
            bitset[normal_member >> 3] |= 1 << (normal_member & 7)
    return bytes(bitset)
def _rodata_pointer_to_raw(pointer: int) -> int:
    raw = pointer - 0x100000
    if raw < 0:
        raise ValueError(f"invalid retail rodata pointer 0x{pointer:08x}")
    return raw


def install(code,folder,layout):
    import csv
    def rows(name):
        with (folder/name).open(encoding='utf-8') as f:
            reader=csv.reader(f)
            next(reader)
            return [tuple(map(int,r)) for r in reader]
    icons=rows('icons/forms.csv')
    cries=rows('audio/cries.csv')
    if [m for m,s,f in icons]!=list(range(1372,1508)):
        raise ValueError('Icon member order changed')
    keys=[s+(f<<11) for _,s,f in icons]
    if len(set(keys))!=136:
        raise ValueError('Duplicate icon')
    flip_start = int(layout['flip'], 16)
    cry_start = int(layout['cries'], 16)
    flip = build_flip_delta_bitset(code, flip_start)
    block=flip+struct.pack('<136H',*keys)
    code[flip_start:flip_start+STOCK_FLIP_TABLE_SIZE]=block.ljust(STOCK_FLIP_TABLE_SIZE,b'\0')
    lookup=sorted((s+(f<<11),clip) for s,f,clip in cries)
    if len(lookup)!=136 or len(dict(lookup))!=136:
        raise ValueError('Unexpected cry count or duplicate form')
    packed = b''.join(struct.pack('<HH',k,v) for k,v in lookup+[(65535,32768)])
    if len(packed) != 0x224 or any(code[cry_start:cry_start+len(packed)]):
        raise ValueError('Expected empty space for the cry lookup table')
    code[cry_start:cry_start+len(packed)] = packed


def install_mega_sources(code, romfs, layout):
    from archives import gameplay, resources

    def expanded(key):
        source = romfs/'a'/key[0]/key[1]/key[2]
        return gameplay.split(key, resources.generate(key, source.read_bytes()))

    personal = expanded('017')
    routes = expanded('015')
    sources = {}
    for species in range(1, 1026):
        row = gameplay.fields('017', personal[species])
        first = row['form_index']
        for form in range(row['form_count'] if first else 1):
            index = first + form - 1 if form else species
            for target, *_ in gameplay.fields('015', routes[index])['routes']:
                key = species | (target << 11)
                if not 0 < target < 32:
                    raise ValueError(f'Invalid Mega destination {species}:{target}')
                # Shared destinations (Greninja) default to the first source.
                sources.setdefault(key, form)

    # The party cleanup loop stops at the first key >= the current form.
    entries = sorted(sources.items()) + [(0xffff, 0)]
    data = b''.join(struct.pack('<HBx', *entry) for entry in entries)
    start = int(layout['cries'], 16) + 0x224
    end = start + len(data)
    if end > (start | 0xfff) + 1 or any(code[start:end]):
        raise ValueError('No space for Mega source forms after the cry table')
    code[start:end] = data
