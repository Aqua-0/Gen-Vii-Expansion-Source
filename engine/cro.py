#!/usr/bin/env python3
"""Expand a pinned clean-retail Battle.cro without changing its semantics."""

from __future__ import annotations

import hashlib
import struct
from dataclasses import dataclass
from typing import Any




FORMAT = "gen7-expansion-mechanics-cro-expansion-v1"
MANIFEST_FORMAT = "gen7-expansion-mechanics-cro-expansion-manifest-v1"
MAGIC_CRO0 = 0x304F5243
HASH_BLOCK_SIZE = 0x80
HEADER_SIZE = 0x138
PAGE_SIZE = 0x1000
RELOCATION_ENTRY_SIZE = 12

HEADER_FILE_SIZE = 0x90
HEADER_TEXT_OFFSET = 0xB0
HEADER_TEXT_REGION_SIZE = 0xB4
HEADER_DATA_OFFSET = 0xB8
HEADER_DATA_SIZE = 0xBC
HEADER_NAME_OFFSET = 0xC0
HEADER_SEGMENT_TABLE = 0xC8
HEADER_SEGMENT_COUNT = 0xCC

# These fields are absolute file offsets.  The control/prologue/epilogue and
# unresolved fields at 0xA0..0xAC are segment-tagged addresses and must not be
# shifted.
HEADER_FILE_POINTER_FIELDS = (
    (0x84, "module_name"),
    (HEADER_TEXT_OFFSET, "text_region"),
    (HEADER_DATA_OFFSET, "data_region"),
    (HEADER_NAME_OFFSET, "name_region"),
    (HEADER_SEGMENT_TABLE, "segment_table"),
    (0xD0, "named_export_table"),
    (0xD8, "indexed_export_table"),
    (0xE0, "export_string_table"),
    (0xE8, "export_tree"),
    (0xF0, "import_module_table"),
    (0xF8, "external_relocation_table"),
    (0x100, "named_import_table"),
    (0x108, "indexed_import_table"),
    (0x110, "anonymous_import_table"),
    (0x118, "import_string_table"),
    (0x120, "offset_export_table"),
    (0x128, "internal_relocation_table"),
    (0x130, "static_relocation_table"),
)

RELOCATION_TABLE_FIELDS = (
    ("external", 0xF8, 0xFC),
    ("internal", 0x128, 0x12C),
    ("static", 0x130, 0x134),
)


@dataclass(frozen=True)
class Segment:
    index: int
    file_offset: int
    size: int
    kind: int

    @property
    def end_offset(self) -> int | None:
        if self.file_offset == 0:
            return None
        return self.file_offset + self.size


@dataclass(frozen=True)
class RelocationTarget:
    table: str
    index: int
    segment: int
    segment_offset: int
    file_offset: int | None
    raw_entry: bytes


def _number(value: int | str) -> int:
    return value if isinstance(value, int) else int(value, 0)


def _sha256(data: bytes | bytearray) -> str:
    return hashlib.sha256(bytes(data)).hexdigest()


def _read_u32(data: bytes | bytearray, offset: int) -> int:
    if offset < 0 or offset + 4 > len(data):
        raise ValueError(f"u32 offset is outside the CRO: 0x{offset:x}")
    return struct.unpack_from("<I", data, offset)[0]


def _write_u32(data: bytearray, offset: int, value: int) -> None:
    if offset < 0 or offset + 4 > len(data):
        raise ValueError(f"u32 offset is outside the CRO: 0x{offset:x}")
    struct.pack_into("<I", data, offset, value & 0xFFFFFFFF)


def _read_module_name(data: bytes | bytearray) -> str:
    offset = _read_u32(data, 0x84)
    if offset <= 0 or offset >= len(data):
        raise ValueError("Battle.cro has an invalid module-name offset")
    end = bytes(data).find(b"\0", offset, min(offset + 64, len(data)))
    if end < 0:
        raise ValueError("Battle.cro module name is not terminated")
    return bytes(data[offset:end]).decode("ascii", "strict")


def _segments(data: bytes | bytearray) -> tuple[Segment, ...]:
    table = _read_u32(data, HEADER_SEGMENT_TABLE)
    count = _read_u32(data, HEADER_SEGMENT_COUNT)
    if count <= 0 or count > 16:
        raise ValueError(f"Battle.cro has an invalid segment count: {count}")
    if table <= 0 or table + count * 12 > len(data):
        raise ValueError("Battle.cro segment table is outside the file")
    return tuple(
        Segment(
            index=index,
            file_offset=_read_u32(data, table + index * 12),
            size=_read_u32(data, table + index * 12 + 4),
            kind=_read_u32(data, table + index * 12 + 8),
        )
        for index in range(count)
    )


def _relocation_targets(data: bytes | bytearray) -> tuple[RelocationTarget, ...]:
    segments = _segments(data)
    targets: list[RelocationTarget] = []
    for label, table_field, count_field in RELOCATION_TABLE_FIELDS:
        table = _read_u32(data, table_field)
        count = _read_u32(data, count_field)
        if count == 0:
            continue
        end = table + count * RELOCATION_ENTRY_SIZE
        if table <= 0 or end > len(data):
            raise ValueError(f"Battle.cro has an invalid {label} relocation table")
        for index in range(count):
            entry_offset = table + index * RELOCATION_ENTRY_SIZE
            entry = bytes(data[entry_offset : entry_offset + RELOCATION_ENTRY_SIZE])
            patch_tag = _read_u32(data, entry_offset)
            segment_index = patch_tag & 0xF
            segment_offset = patch_tag >> 4
            if segment_index >= len(segments):
                raise ValueError(
                    f"{label} relocation {index} uses invalid segment "
                    f"{segment_index}"
                )
            segment = segments[segment_index]
            if segment_offset + 4 > segment.size:
                raise ValueError(
                    f"{label} relocation {index} patches outside segment "
                    f"{segment_index}: 0x{segment_offset:x}"
                )
            file_offset = None
            if segment.file_offset != 0:
                file_offset = segment.file_offset + segment_offset
                if file_offset + 4 > len(data):
                    raise ValueError(
                        f"{label} relocation {index} resolves outside Battle.cro"
                    )
            targets.append(
                RelocationTarget(
                    table=label,
                    index=index,
                    segment=segment_index,
                    segment_offset=segment_offset,
                    file_offset=file_offset,
                    raw_entry=entry,
                )
            )
    return tuple(targets)


def _expect_u32(data: bytes, offset: int, expected: int, label: str) -> None:
    actual = _read_u32(data, offset)
    if actual != expected:
        raise ValueError(
            f"{label} mismatch at 0x{offset:x}: expected 0x{expected:x}, "
            f"found 0x{actual:x}"
        )


def _expect_segment(
    segments: tuple[Segment, ...], index: int, raw: list[int | str], label: str
) -> None:
    expected = tuple(_number(value) for value in raw)
    actual_segment = segments[index]
    actual = (
        actual_segment.file_offset,
        actual_segment.size,
        actual_segment.kind,
    )
    if actual != expected:
        raise ValueError(f"{label} mismatch: expected {expected}, found {actual}")


def _validate_spec_and_baseline(source: bytes, spec: dict[str, Any]) -> None:
    expected = spec["expected"]
    if len(source) != _number(expected["file_size"]):
        raise ValueError(
            f"Battle.cro file-size signature mismatch: expected "
            f"0x{_number(expected['file_size']):x}, found 0x{len(source):x}"
        )
    _expect_u32(source, 0x80, MAGIC_CRO0, "CRO magic")
    _expect_u32(source, HEADER_FILE_SIZE, len(source), "CRO header file size")
    if _read_module_name(source) != expected["module_name"]:
        raise ValueError(
            f"module-name mismatch: expected {expected['module_name']!r}, "
            f"found {_read_module_name(source)!r}"
        )
    actual_hash_block = _sha256(source[:HASH_BLOCK_SIZE])
    if actual_hash_block != expected["hash_block_sha256"]:
        raise ValueError(
            "Battle.cro hash-block signature mismatch: expected "
            f"{expected['hash_block_sha256']}, found {actual_hash_block}"
        )
    _expect_u32(
        source,
        HEADER_SEGMENT_TABLE,
        _number(expected["segment_table"]),
        "segment-table offset",
    )
    _expect_u32(
        source,
        HEADER_SEGMENT_COUNT,
        _number(expected["segment_count"]),
        "segment count",
    )
    segments = _segments(source)
    _expect_segment(segments, 0, expected["code_segment"], "code segment")
    _expect_segment(segments, 1, expected["rodata_segment"], "rodata segment")
    _expect_segment(segments, 2, expected["data_segment"], "data segment")
    _expect_segment(segments, 3, expected["bss_segment"], "BSS segment")

    count_fields = (
        (0xD4, "named_export_count"),
        (0xF4, "import_module_count"),
        (0xFC, "external_relocation_count"),
        (0x104, "named_import_count"),
        (0x10C, "indexed_import_count"),
        (0x114, "anonymous_import_count"),
        (0x124, "offset_export_count"),
        (0x12C, "internal_relocation_count"),
        (0x134, "static_relocation_count"),
    )
    for offset, key in count_fields:
        _expect_u32(source, offset, _number(expected[key]), key)

    code = segments[0]
    rodata = segments[1]
    if code.end_offset is None or code.end_offset > rodata.file_offset:
        raise ValueError("Battle.cro code and rodata segments overlap")
    gap = source[code.end_offset : rodata.file_offset]
    if not gap or any(gap):
        raise ValueError(
            "Battle.cro code-to-rodata gap is not non-empty zero padding"
        )

    targets = _relocation_targets(source)
    overlaps = [
        target
        for target in targets
        if target.file_offset is not None
        and target.file_offset < rodata.file_offset
        and target.file_offset + 4 > code.end_offset
    ]
    if overlaps:
        preview = ", ".join(
            f"{target.table}[{target.index}]@0x{target.file_offset:x}"
            for target in overlaps[:8]
        )
        raise ValueError(
            "code-to-rodata expansion gap overlaps loader relocation targets: "
            f"{preview}"
        )


class _RewriteRecorder:
    def __init__(
        self,
        source: bytes,
        output: bytearray,
        insertion_offset: int,
        growth: int,
    ) -> None:
        self.source = source
        self.output = output
        self.insertion_offset = insertion_offset
        self.growth = growth
        self.writes: list[dict[str, Any]] = []

    def shifted_location(self, source_offset: int) -> int:
        if source_offset < self.insertion_offset:
            return source_offset
        return source_offset + self.growth

    def shifted_pointer(self, value: int, label: str) -> int:
        if value < self.insertion_offset:
            return value
        if value >= len(self.source):
            raise ValueError(
                f"{label} contains an out-of-file pointer 0x{value:x}"
            )
        return value + self.growth

    def write(
        self,
        source_offset: int,
        replacement: int,
        kind: str,
        *,
        output_offset: int | None = None,
    ) -> None:
        if output_offset is None:
            output_offset = self.shifted_location(source_offset)
        expected = _read_u32(self.source, source_offset)
        actual = _read_u32(self.output, output_offset)
        if actual != expected:
            raise ValueError(
                f"rewrite precondition failed for {kind}: source "
                f"0x{source_offset:x} expected 0x{expected:x}, output "
                f"0x{output_offset:x} contains 0x{actual:x}"
            )
        if replacement == expected:
            return
        _write_u32(self.output, output_offset, replacement)
        self.writes.append(
            {
                "kind": kind,
                "source_offset": source_offset,
                "output_offset": output_offset,
                "length": 4,
                "expected": struct.pack("<I", expected).hex(),
                "replacement": struct.pack("<I", replacement).hex(),
                "expected_value": expected,
                "replacement_value": replacement,
            }
        )

    def pointer(self, source_offset: int, kind: str) -> None:
        value = _read_u32(self.source, source_offset)
        self.write(
            source_offset,
            self.shifted_pointer(value, kind),
            kind,
        )


def _coalesced_write_ranges(writes: list[dict[str, Any]]) -> list[dict[str, Any]]:
    if not writes:
        return []
    ordered = sorted(writes, key=lambda item: item["output_offset"])
    ranges: list[dict[str, Any]] = []
    start = ordered[0]["output_offset"]
    end = start + ordered[0]["length"]
    kinds = {ordered[0]["kind"]}
    write_count = 1
    for item in ordered[1:]:
        item_start = item["output_offset"]
        item_end = item_start + item["length"]
        if item_start == end:
            end = item_end
            kinds.add(item["kind"])
            write_count += 1
            continue
        ranges.append(
            {
                "output_offset": start,
                "size": end - start,
                "write_count": write_count,
                "kinds": sorted(kinds),
            }
        )
        start, end = item_start, item_end
        kinds = {item["kind"]}
        write_count = 1
    ranges.append(
        {
            "output_offset": start,
            "size": end - start,
            "write_count": write_count,
            "kinds": sorted(kinds),
        }
    )
    return ranges


def _rewrite_absolute_tables(
    source: bytes,
    output: bytearray,
    insertion_offset: int,
    growth: int,
) -> _RewriteRecorder:
    recorder = _RewriteRecorder(source, output, insertion_offset, growth)

    recorder.write(
        HEADER_FILE_SIZE,
        len(source) + growth,
        "header.file_size",
        output_offset=HEADER_FILE_SIZE,
    )
    recorder.write(
        HEADER_TEXT_REGION_SIZE,
        _read_u32(source, HEADER_TEXT_REGION_SIZE) + growth,
        "header.text_region_size",
        output_offset=HEADER_TEXT_REGION_SIZE,
    )
    for field_offset, label in HEADER_FILE_POINTER_FIELDS:
        value = _read_u32(source, field_offset)
        replacement = recorder.shifted_pointer(value, f"header.{label}")
        recorder.write(
            field_offset,
            replacement,
            f"header.{label}",
            output_offset=field_offset,
        )

    source_segments = _segments(source)
    source_segment_table = _read_u32(source, HEADER_SEGMENT_TABLE)
    for segment in source_segments:
        entry = source_segment_table + segment.index * 12
        if segment.file_offset != 0:
            replacement_offset = recorder.shifted_pointer(
                segment.file_offset, f"segment[{segment.index}].file_offset"
            )
            recorder.write(
                entry,
                replacement_offset,
                f"segment[{segment.index}].file_offset",
            )
        if segment.index == 0:
            recorder.write(
                entry + 4,
                segment.size + growth,
                "segment[0].code_size",
            )

    named_export_table = _read_u32(source, 0xD0)
    named_export_count = _read_u32(source, 0xD4)
    for index in range(named_export_count):
        recorder.pointer(
            named_export_table + index * 8,
            f"named_export[{index}].name_offset",
        )

    import_module_table = _read_u32(source, 0xF0)
    import_module_count = _read_u32(source, 0xF4)
    for index in range(import_module_count):
        entry = import_module_table + index * 20
        for relative, field in (
            (0, "name_offset"),
            (4, "indexed_import_subtable"),
            (12, "anonymous_import_subtable"),
        ):
            recorder.pointer(
                entry + relative,
                f"import_module[{index}].{field}",
            )

    named_import_table = _read_u32(source, 0x100)
    named_import_count = _read_u32(source, 0x104)
    for index in range(named_import_count):
        entry = named_import_table + index * 8
        recorder.pointer(entry, f"named_import[{index}].name_offset")
        recorder.pointer(
            entry + 4,
            f"named_import[{index}].relocation_offset",
        )

    indexed_import_count = _read_u32(source, 0x10C)
    if indexed_import_count != 0:
        raise ValueError(
            "non-empty indexed import tables are not supported by this "
            "clean-retail Battle.cro expander"
        )

    anonymous_import_table = _read_u32(source, 0x110)
    anonymous_import_count = _read_u32(source, 0x114)
    for index in range(anonymous_import_count):
        entry = anonymous_import_table + index * 8
        recorder.pointer(
            entry + 4,
            f"anonymous_import[{index}].relocation_offset",
        )

    if _read_u32(source, 0x124) != 0:
        raise ValueError("non-empty offset export tables are not supported")
    if _read_u32(source, 0x134) != 0:
        raise ValueError("non-empty static relocation tables are not supported")

    recorder.writes.sort(key=lambda item: item["output_offset"])
    return recorder


def _validate_expanded_output(
    source: bytes,
    output: bytes,
    insertion_offset: int,
    growth: int,
) -> dict[str, Any]:
    if len(output) != len(source) + growth:
        raise AssertionError("expanded CRO has an unexpected file size")
    if output[:HASH_BLOCK_SIZE] != source[:HASH_BLOCK_SIZE]:
        raise AssertionError("expanded CRO changed the retail hash block")
    if _read_u32(output, HEADER_FILE_SIZE) != len(output):
        raise AssertionError("expanded CRO header file size was not updated")
    if _read_module_name(output) != _read_module_name(source):
        raise AssertionError("expanded CRO changed the module name")

    source_segments = _segments(source)
    output_segments = _segments(output)
    if len(source_segments) != len(output_segments):
        raise AssertionError("expanded CRO changed the segment count")
    for old, new in zip(source_segments, output_segments):
        expected_offset = old.file_offset
        if expected_offset >= insertion_offset:
            expected_offset += growth
        expected_size = old.size + growth if old.index == 0 else old.size
        expected = (expected_offset, expected_size, old.kind)
        actual = (new.file_offset, new.size, new.kind)
        if actual != expected:
            raise AssertionError(
                f"expanded segment {old.index} is {actual}, expected {expected}"
            )

    old_code = source_segments[0]
    new_code = output_segments[0]
    old_rodata = source_segments[1]
    new_rodata = output_segments[1]
    old_data = source_segments[2]
    new_data = output_segments[2]
    assert old_code.end_offset is not None
    assert new_code.end_offset is not None
    reserve = output[old_code.end_offset : new_code.end_offset]
    if len(reserve) != growth or any(reserve):
        raise AssertionError("new executable reserve is not entirely zero-filled")
    if output[
        new_rodata.file_offset : new_rodata.file_offset + new_rodata.size
    ] != source[
        old_rodata.file_offset : old_rodata.file_offset + old_rodata.size
    ]:
        raise AssertionError("rodata bytes were not preserved while shifting")
    if output[
        new_data.file_offset : new_data.file_offset + new_data.size
    ] != source[old_data.file_offset : old_data.file_offset + old_data.size]:
        raise AssertionError("data bytes were not preserved while shifting")

    old_targets = _relocation_targets(source)
    new_targets = _relocation_targets(output)
    if len(old_targets) != len(new_targets):
        raise AssertionError("expanded CRO changed the relocation count")
    for old, new in zip(old_targets, new_targets):
        if (
            old.table,
            old.index,
            old.segment,
            old.segment_offset,
            old.raw_entry,
        ) != (
            new.table,
            new.index,
            new.segment,
            new.segment_offset,
            new.raw_entry,
        ):
            raise AssertionError(
                f"relocation identity changed at {old.table}[{old.index}]"
            )
        expected_file_offset = old.file_offset
        if expected_file_offset is not None and expected_file_offset >= insertion_offset:
            expected_file_offset += growth
        if new.file_offset != expected_file_offset:
            raise AssertionError(
                f"relocation target mapping changed at {old.table}[{old.index}]"
            )
        if (
            new.file_offset is not None
            and new.file_offset < new_code.end_offset
            and new.file_offset + 4 > old_code.end_offset
        ):
            raise AssertionError(
                f"relocation {new.table}[{new.index}] overlaps executable reserve"
            )

    table_hashes: dict[str, dict[str, Any]] = {}
    for label, table_field, count_field in RELOCATION_TABLE_FIELDS:
        old_table = _read_u32(source, table_field)
        new_table = _read_u32(output, table_field)
        count = _read_u32(source, count_field)
        size = count * RELOCATION_ENTRY_SIZE
        old_bytes = source[old_table : old_table + size]
        new_bytes = output[new_table : new_table + size]
        if old_bytes != new_bytes:
            raise AssertionError(f"{label} relocation table bytes changed")
        table_hashes[label] = {
            "count": count,
            "source_offset": old_table,
            "output_offset": new_table,
            "size": size,
            "sha256": _sha256(old_bytes),
        }

    return {
        "target_count": len(old_targets),
        "tables": table_hashes,
    }


def expand_verified_source(
    source: bytes,
    spec: dict[str, Any],
) -> tuple[bytes, _RewriteRecorder, dict[str, Any]]:
    """Expand an already signature-verified clean Battle CRO in memory.

    Keeping the structural transform separate from file output lets later
    mechanics builders compose code hooks onto the exact same validated
    expansion without accepting a previously modified CRO as an input.
    """

    _validate_spec_and_baseline(source, spec)

    growth = _number(spec["growth"])
    if growth <= 0 or growth % PAGE_SIZE:
        raise ValueError("CRO growth must be a positive 0x1000-byte multiple")
    if growth > 0x800000:
        raise ValueError("CRO growth exceeds the supported 8 MiB safety limit")
    fill = bytes.fromhex(spec["fill_byte"])
    if fill != b"\0":
        raise ValueError("the no-op executable reserve must use fill byte 00")
    if spec.get("hash_mode") != "preserve_retail_hash_block":
        raise ValueError("unsupported CRO hash mode")

    source_segments = _segments(source)
    insertion_offset = source_segments[1].file_offset
    output = bytearray(
        source[:insertion_offset]
        + fill * growth
        + source[insertion_offset:]
    )
    recorder = _rewrite_absolute_tables(
        source,
        output,
        insertion_offset,
        growth,
    )
    relocation_summary = _validate_expanded_output(
        source,
        bytes(output),
        insertion_offset,
        growth,
    )
    return bytes(output), recorder, relocation_summary


