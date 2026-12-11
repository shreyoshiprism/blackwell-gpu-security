#!/usr/bin/env python3

import re
import sys
from collections import Counter
from pathlib import Path

INSTRUCTION_PATTERN = re.compile(
    r"/\*([0-9a-fA-F]+)\*/\s+([A-Za-z][A-Za-z0-9_.]*)"
)

def classify(opcode):
    base = opcode.split(".")[0]

    if base.startswith(("LD", "LDC", "LDU")):
        return "Memory loads"

    if base.startswith("ST"):
        return "Memory stores"

    if base.startswith(("BRA", "BRX", "JMP", "CALL", "RET")):
        return "Control flow"

    if base in ("EXIT", "TRAP"):
        return "Control flow"

    if base.startswith(("IADD", "IMAD", "FADD", "FMUL",
                        "FFMA", "HFMA", "MUFU", "LOP")):
        return "Arithmetic / logic"

    return "Other"


def analyze(filename):
    text = Path(filename).read_text(errors="replace")

    opcodes = Counter()
    categories = Counter()
    instructions = []

    for line in text.splitlines():
        match = INSTRUCTION_PATTERN.search(line)

        if not match:
            continue

        address, opcode = match.groups()

        instructions.append((address, opcode))
        opcodes[opcode] += 1
        categories[classify(opcode)] += 1

    print(f"\nSASS analysis: {filename}")
    print("=" * 45)

    print(f"Total instructions: {len(instructions)}")

    print("\nInstruction categories:")
    for category, count in categories.most_common():
        print(f"  {category:<24} {count}")

    print("\nOpcode frequencies:")
    for opcode, count in opcodes.most_common():
        print(f"  {opcode:<20} {count}")

    print("\nInstruction listing:")
    for address, opcode in instructions:
        print(f"  {address}: {opcode}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python3 sass_analyzer.py <file.sass>")
        sys.exit(1)

    analyze(sys.argv[1])
