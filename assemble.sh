#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_file=${1:-programs/program.s}
build_dir="${TMPDIR:-/tmp}/pipelined_riscv_assembly"
mkdir -p "$build_dir"

if [ ! -f "$source_file" ]; then
    echo "Assembly source not found: $source_file" >&2
    exit 1
fi

riscv64-elf-as -march=rv64i -mabi=lp64 \
    -o "$build_dir/program.o" "$source_file"
riscv64-elf-ld -e _start -Ttext=0 \
    -o "$build_dir/program.elf" "$build_dir/program.o"
riscv64-elf-objcopy --only-section=.text -O binary \
    "$build_dir/program.elf" "$build_dir/program.bin"
python3 "$project_dir/scripts/bin_to_hex.py" \
    "$build_dir/program.bin" "$project_dir/programs/program.hex"
