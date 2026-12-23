"""Codec for the encrypted one-section text members shared by Gen 7 and Z-A."""

from __future__ import annotations

import struct
from dataclasses import dataclass


KEY_BASE = 0x7C89
KEY_ADVANCE = 0x2983


@dataclass(frozen=True)
class TextMember:
    lines: tuple[str, ...]
    flags: tuple[int, ...]


def _crypt_words(data: bytes, key: int) -> bytes:
    if len(data) % 2:
        raise ValueError("text line has an odd byte length")
    output = bytearray(len(data))
    for offset in range(0, len(data), 2):
        word = struct.unpack_from("<H", data, offset)[0] ^ key
        struct.pack_into("<H", output, offset, word)
        key = ((key << 3) & 0xFFFF) | (key >> 13)
    return bytes(output)


def decode_text_member(data: bytes) -> TextMember:
    if len(data) < 0x14:
        raise ValueError("text member is too small")
    sections, count, total_length, initial_key, section_offset = struct.unpack_from(
        "<HHIII", data
    )
    if sections != 1 or initial_key != 0 or section_offset != 0x10:
        raise ValueError("unsupported text header")
    if section_offset + total_length != len(data):
        raise ValueError("text member size does not match its header")
    if struct.unpack_from("<I", data, section_offset)[0] != total_length:
        raise ValueError("text section length does not match its header")

    table = section_offset + 4
    table_end_relative = 4 + count * 8
    lines: list[str] = []
    flags: list[int] = []
    previous_end = table_end_relative
    for index in range(count):
        relative, length, line_flags = struct.unpack_from(
            "<IHH", data, table + index * 8
        )
        if relative < previous_end:
            raise ValueError(f"text line {index} overlaps the preceding line")
        gap = data[section_offset + previous_end : section_offset + relative]
        if gap != b"\0" * len(gap):
            raise ValueError(f"text line {index} has nonzero alignment padding")
        start = section_offset + relative
        end = start + length * 2
        if end > len(data):
            raise ValueError(f"text line {index} is out of range")
        plain = _crypt_words(
            data[start:end], (KEY_BASE + KEY_ADVANCE * index) & 0xFFFF
        )
        words = struct.unpack(f"<{length}H", plain)
        try:
            # Message control tags can contain zero-valued parameters. The
            # actual string terminator is therefore the final decrypted zero,
            # not necessarily the first one.
            terminator = max(index for index, word in enumerate(words) if word == 0)
        except ValueError as exc:
            raise ValueError(f"text line {index} has no terminator") from exc
        lines.append("".join(chr(word) for word in words[:terminator]))
        flags.append(line_flags)
        previous_end = relative + length * 2
    trailing = data[section_offset + previous_end :]
    if trailing != b"\0" * len(trailing):
        raise ValueError("text member has nonzero trailing padding")
    return TextMember(tuple(lines), tuple(flags))


def encode_text_member(lines: list[str], flags: list[int] | None = None, *, align=True) -> bytes:
    if not lines or len(lines) > 0xFFFF:
        raise ValueError("text member requires between 1 and 65535 lines")
    if flags is None:
        flags = [0] * len(lines)
    if len(flags) != len(lines):
        raise ValueError("text line and flag counts differ")
    if any(not 0 <= value <= 0xFFFF for value in flags):
        raise ValueError("text flags must fit u16")

    encoded: list[bytes] = []
    encoded_word_lengths: list[int] = []
    for index, line in enumerate(lines):
        words: list[int] = []
        for character in line:
            value = ord(character)
            if value > 0xFFFF:
                raise ValueError(
                    f"line {index} contains unsupported character U+{value:06X}"
                )
            words.append(value)
        words.append(0)
        plain = struct.pack(f"<{len(words)}H", *words)
        encrypted = _crypt_words(
            plain, (KEY_BASE + KEY_ADVANCE * index) & 0xFFFF
        )
        encoded_word_lengths.append(len(words))
        if align and len(encrypted) % 4:
            encrypted += b"\0\0"
        encoded.append(encrypted)

    relative = 4 + len(lines) * 8
    offsets: list[int] = []
    for line in encoded:
        offsets.append(relative)
        relative += len(line)
    if not align and relative % 4:
        encoded[-1] += b"\0\0"
        relative += 2
    total_length = relative

    output = bytearray(
        struct.pack("<HHIII", 1, len(lines), total_length, 0, 0x10)
    )
    output += struct.pack("<I", total_length)
    for offset, word_length, line_flags in zip(
        offsets, encoded_word_lengths, flags, strict=True
    ):
        # The row length excludes the zero bytes used to align the following
        # row to four bytes. Counting alignment as text is tolerated by many
        # Western rows (which often need no padding), but breaks Japanese
        # message members during boot-time parsing.
        output += struct.pack("<IHH", offset, word_length, line_flags)
    output += b"".join(encoded)
    return bytes(output)
