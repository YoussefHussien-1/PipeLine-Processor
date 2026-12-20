#!/usr/bin/env python3
"""Convert little-endian 32-bit RISC-V instructions to readmemh words."""

import sys
from pathlib import Path


def main():
    if len(sys.argv) != 3:
        raise SystemExit("usage: bin_to_hex.py input.bin output.hex")

    binary_path = Path(sys.argv[1])
    hex_path = Path(sys.argv[2])
    binary_data = binary_path.read_bytes()

    if len(binary_data) % 4 != 0:
        raise SystemExit("error: code size is not a whole number of 32-bit instructions")

    instruction_count = len(binary_data) // 4
    if instruction_count > 256:
        raise SystemExit("error: program is larger than the 256-word instruction memory")

    lines = []
    for offset in range(0, len(binary_data), 4):
        instruction = int.from_bytes(binary_data[offset:offset + 4], "little")
        lines.append(f"{instruction:08x}")

    hex_path.write_text("\n".join(lines) + "\n", encoding="ascii")
    print(f"Wrote {instruction_count} instructions to {hex_path}")


if __name__ == "__main__":
    main()
