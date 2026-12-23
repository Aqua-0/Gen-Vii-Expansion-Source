"""Strict Nintendo LZ11 codec used by compiled USUM archive members."""

from __future__ import annotations

from collections import defaultdict


MAX_DECOMPRESSED_SIZE = 256 * 1024 * 1024
MAX_24BIT_SIZE = 0xFFFFFF
WINDOW_SIZE = 0x1000


def decompressed_size(data: bytes) -> tuple[int, int]:
    """Return ``(decoded_size, header_size)`` for an LZ11 stream."""
    if len(data) < 4 or data[0] != 0x11:
        raise ValueError("input is not an LZ11 stream")
    size = int.from_bytes(data[1:4], "little")
    header_size = 4
    if size == 0:
        if len(data) < 8:
            raise ValueError("truncated LZ11 extended header")
        size = int.from_bytes(data[4:8], "little")
        header_size = 8
    if size <= 0 or size > MAX_DECOMPRESSED_SIZE:
        raise ValueError(f"invalid LZ11 decoded size: {size}")
    return size, header_size


def is_lz11(data: bytes) -> bool:
    try:
        size, header_size = decompressed_size(data)
    except ValueError:
        return False
    return size + header_size > len(data)


def decompress(data: bytes) -> bytes:
    output_size, source = decompressed_size(data)
    output = bytearray()

    while len(output) < output_size:
        if source >= len(data):
            raise ValueError("truncated LZ11 flag byte")
        flags = data[source]
        source += 1
        for bit in range(7, -1, -1):
            if len(output) >= output_size:
                break
            if not flags & (1 << bit):
                if source >= len(data):
                    raise ValueError("truncated LZ11 literal")
                output.append(data[source])
                source += 1
                continue

            if source >= len(data):
                raise ValueError("truncated LZ11 back-reference")
            first = data[source]
            source += 1
            high = first >> 4
            if high == 0:
                if source + 2 > len(data):
                    raise ValueError("truncated LZ11 long back-reference")
                second, third = data[source : source + 2]
                source += 2
                length = (((first & 0x0F) << 4) | (second >> 4)) + 0x11
                displacement = ((second & 0x0F) << 8) | third
            elif high == 1:
                if source + 3 > len(data):
                    raise ValueError("truncated LZ11 extra-long back-reference")
                second, third, fourth = data[source : source + 3]
                source += 3
                length = (
                    ((first & 0x0F) << 12) | (second << 4) | (third >> 4)
                ) + 0x111
                displacement = ((third & 0x0F) << 8) | fourth
            else:
                if source >= len(data):
                    raise ValueError("truncated LZ11 short back-reference")
                second = data[source]
                source += 1
                length = high + 1
                displacement = ((first & 0x0F) << 8) | second

            distance = displacement + 1
            if distance > len(output):
                raise ValueError(
                    f"invalid LZ11 displacement {distance} at output {len(output)}"
                )
            for _ in range(min(length, output_size - len(output))):
                output.append(output[-distance])

    return bytes(output)


def compress(data: bytes) -> bytes:
    """Encode a byte string using valid 24-bit-size Nintendo LZ11."""
    source_data = bytes(data)
    if not source_data:
        raise ValueError("cannot encode an empty LZ11 stream")
    if len(source_data) > MAX_24BIT_SIZE:
        raise ValueError("LZ11 input exceeds the 24-bit size limit")

    output = bytearray(
        (0x11, len(source_data) & 0xFF, (len(source_data) >> 8) & 0xFF,
         (len(source_data) >> 16) & 0xFF)
    )
    positions: dict[int, list[int]] = defaultdict(list)

    def key_at(position: int) -> int:
        return (
            source_data[position]
            | (source_data[position + 1] << 8)
            | (source_data[position + 2] << 16)
        )

    def remember(position: int) -> None:
        if position + 2 >= len(source_data):
            return
        bucket = positions[key_at(position)]
        bucket.append(position)
        if len(bucket) > 64:
            del bucket[:-64]

    position = 0
    while position < len(source_data):
        flag_offset = len(output)
        output.append(0)
        flags = 0

        for bit in range(7, -1, -1):
            if position >= len(source_data):
                break
            best_length = 0
            best_distance = 0
            remaining = len(source_data) - position
            if remaining >= 3:
                oldest = max(0, position - WINDOW_SIZE)
                max_length = min(remaining, 0x110)
                for candidate in reversed(positions.get(key_at(position), ())):
                    if candidate < oldest:
                        break
                    distance = position - candidate
                    if not 0 < distance <= WINDOW_SIZE:
                        continue
                    length = 3
                    while (
                        length < max_length
                        and source_data[candidate + length]
                        == source_data[position + length]
                    ):
                        length += 1
                    if length > best_length:
                        best_length = length
                        best_distance = distance
                        if length == max_length:
                            break

            if best_length < 3:
                output.append(source_data[position])
                advance = 1
            else:
                flags |= 1 << bit
                advance = best_length
                displacement = best_distance - 1
                if advance <= 0x10:
                    output.extend(
                        (
                            ((advance - 1) << 4) | (displacement >> 8),
                            displacement & 0xFF,
                        )
                    )
                else:
                    encoded_length = advance - 0x11
                    output.extend(
                        (
                            (encoded_length >> 4) & 0x0F,
                            ((encoded_length & 0x0F) << 4)
                            | (displacement >> 8),
                            displacement & 0xFF,
                        )
                    )

            end = position + advance
            for consumed in range(position, end):
                remember(consumed)
            position = end

        output[flag_offset] = flags

    return bytes(output)
