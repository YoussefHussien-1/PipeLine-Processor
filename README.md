# 5-Stage Pipelined RISC-V Processor

This project implements a 64-bit, in-order RISC-V processor with 32-bit
instructions and five stages: IF, ID, EX, MEM, and WB. The shared architecture
and exact module interfaces are in
[`docs/PIPELINED_PROCESSOR_TEAM_GUIDE.md`](docs/PIPELINED_PROCESSOR_TEAM_GUIDE.md).

## Supported instructions

`add`, `sub`, `and`, `or`, `xor`, `sll`, `srl`, `addi`, `andi`, `ori`, `xori`,
`slli`, `srli`, `ld`, `sd`, `beq`, and signed `blt`.

## How instructions move

The PC fetches an instruction from instruction memory in IF. IF/ID holds it for
decode, register reads, immediate generation, and control generation in ID.
ID/EX carries those values to EX, where forwarding feeds the ALU and branch
comparison. EX/MEM carries the result to data memory in MEM. MEM/WB selects the
load data or ALU result in WB and writes the register file. A load-use
dependency holds the PC and IF/ID for one cycle and inserts a bubble into
ID/EX. A taken branch redirects the PC and flushes the two younger stages.

## Project layout

- `rtl/` contains the processor modules grouped by stage.
- `tb/` contains unit-level and full-processor self-checking testbenches.
- `programs/program.hex` is the instruction image used by the processor test.
- `waveforms/` receives VCD files when testbenches run.

## Run the tests

Install Icarus Verilog, then run this command from the project root:

```sh
sh run_tests.sh
```

The script compiles and runs each unit test and the full-processor test using
Verilog-2001 mode. Test binaries go to a temporary directory; VCD traces are
written under `waveforms/`. For example:

```sh
surfer waveforms/tb_processor.vcd
```

## Write and assemble RISC-V code in VS Code

Edit `programs/program.s`. The installed RISC-V extension provides assembly
syntax highlighting. Press **Cmd+Shift+B** to run the default VS Code task, or
run the same build from a terminal:

```sh
sh assemble.sh programs/program.s
```

The task assembles RV64I code without compressed instructions and regenerates
`programs/program.hex`, which is loaded by Instruction Memory. GNU RISC-V
binutils are required; on macOS install them with:

```sh
brew install riscv64-elf-binutils
```

The processor test program in `programs/program.hex` uses this assembly:

```asm
addi x1, x0, 0
addi x2, x0, 21
addi x3, x2, 10
add  x4, x3, x2
sub  x5, x4, x2
and  x6, x5, x2
or   x7, x6, x2
xor  x8, x7, x2
addi x10, x0, 2
sll  x9, x2, x10
srl  x11, x9, x10
andi x12, x7, 15
ori  x13, x12, 16
xori x14, x13, 3
slli x15, x2, 2
srli x16, x15, 1
sd   x2, 0(x1)
ld   x17, 0(x1)
add  x18, x17, x2
addi x19, x0, 77
sd   x19, 8(x1)
ld   x20, 8(x1)
addi x21, x0, 5
addi x22, x0, 5
beq  x21, x22, taken_target
addi x23, x0, 99       # flushed
sd   x19, 16(x1)       # flushed; memory word 2 stays zero
taken_target:
addi x25, x0, 1
beq  x21, x2, not_taken_target
addi x26, x0, 7        # executes because BEQ is not taken
not_taken_target:
addi x27, x0, 8
addi x28, x0, -1
addi x29, x0, 1
blt  x28, x29, blt_target
addi x30, x0, 99       # flushed
blt_target:
addi x31, x0, 42
```

The processor testbench checks the final registers and memory, exactly one
load-use stall, three resolved branches with two taken, and that wrong-path
instructions changed neither registers nor data memory. Full expected values
are checked in `tb/tb_processor.v`.

The program image contains 36 instructions. Instruction memory initializes its
remaining locations to zero; Icarus may print a harmless `$readmemh` warning
because the file does not fill all 256 memory entries.

The ISA subset has no HALT instruction, so the processor testbench runs a fixed
number of cycles before checking final state. Instruction memory returns zero
for uninitialized words; unsupported zero instructions have no side effects.
