#!/usr/bin/env python3

import struct
import sys
from pathlib import Path

ELF_HEADER = "<16sHHIQQQIHHHHHH"
SECTION_HEADER = "<IIQQQQIIQQ"

SECTION_TYPES = {
    0: "NULL",
    1: "PROGBITS",
    2: "SYMTAB",
    3: "STRTAB",
    4: "RELA",
    5: "HASH",
    6: "DYNAMIC",
    7: "NOTE",
    8: "NOBITS",
    9: "REL",
    11: "DYNSYM",
}

def read_c_string(data, offset):
    if offset >= len(data):
        return "<invalid-name>"

    end = data.find(b"\0", offset)
    if end == -1:
        end = len(data)

    return data[offset:end].decode("utf-8", errors="replace")


def parse_elf(filename):
    data = Path(filename).read_bytes()

    if len(data) < 64:
        raise ValueError("File is too small to contain an ELF64 header")

    header = struct.unpack_from(ELF_HEADER, data, 0)

    ident = header[0]

    if ident[:4] != b"\x7fELF":
        raise ValueError("Not an ELF file")

    if ident[4] != 2:
        raise ValueError("Only ELF64 files are supported")

    if ident[5] != 1:
        raise ValueError("Only little-endian ELF files are supported")

    machine = header[2]
    section_offset = header[6]
    header_size = header[8]
    section_entry_size = header[11]
    section_count = header[12]
    string_table_index = header[13]

    if header_size < 64:
        raise ValueError("Invalid ELF header size")

    if section_entry_size < 64:
        raise ValueError("Invalid section header size")

    if section_count == 0:
        raise ValueError("Extended section numbering is not supported")

    if string_table_index >= section_count:
        raise ValueError("Invalid section-name string table index")

    if section_offset + section_count * section_entry_size > len(data):
        raise ValueError("Section header table exceeds file size")

    sections = []

    for i in range(section_count):
        offset = section_offset + i * section_entry_size

        section = struct.unpack_from(SECTION_HEADER, data, offset)

        sections.append({
            "name_offset": section[0],
            "type": section[1],
            "flags": section[2],
            "address": section[3],
            "offset": section[4],
            "size": section[5],
            "link": section[6],
            "info": section[7],
            "alignment": section[8],
            "entry_size": section[9],
        })

    string_section = sections[string_table_index]
    string_start = string_section["offset"]
    string_end = string_start + string_section["size"]

    if string_end > len(data):
        raise ValueError("Section-name string table exceeds file size")

    string_data = data[string_start:string_end]

    print(f"\nELF file: {filename}")
    print(f"File size: {len(data)} bytes")
    print(f"Architecture machine ID: {machine}")
    print(f"Number of sections: {section_count}")

    print("\n{:<4} {:<24} {:<12} {:>10} {:>10}".format(
        "IDX", "SECTION", "TYPE", "SIZE", "OFFSET"
    ))
    print("-" * 66)

    for i, section in enumerate(sections):
        name = read_c_string(
            string_data, section["name_offset"]
        )

        section_type = SECTION_TYPES.get(
            section["type"], hex(section["type"])
        )

        print("{:<4} {:<24} {:<12} {:>10} {:>10}".format(
            i,
            name[:24],
            section_type,
            section["size"],
            hex(section["offset"]),
        ))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 elf_sections.py <file.cubin>")
        sys.exit(1)

    try:
        parse_elf(sys.argv[1])
    except (OSError, ValueError, struct.error) as error:
        print(f"Parser error: {error}", file=sys.stderr)
        sys.exit(1)
