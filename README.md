# Design and Verification of a Five-Stage Pipelined 64-Bit RISC-V Processor

**Project Technical Report**  
**Repository:** [YoussefHussien-1/PipeLine-Processor](https://github.com/YoussefHussien-1/PipeLine-Processor)

## Abstract

This project presents the RTL implementation and verification environment of a 64-bit, in-order RISC-V processor using a five-stage pipeline. The design processes 32-bit instruction encodings and divides instruction execution into instruction fetch (IF), instruction decode (ID), execute (EX), memory access (MEM), and write-back (WB). The implemented instruction subset includes arithmetic and logical operations, immediate operations, load/store instructions, and conditional branches. Pipeline hazards are handled through data forwarding, load-use stalling, and control-hazard flushing. A set of Verilog testbenches is provided to verify individual modules and processor-level behavior.

**Index Terms—** RISC-V, RV64I, processor architecture, instruction pipeline, data hazard, forwarding, branch handling, Verilog, RTL verification.

## I. Introduction

Pipelining improves instruction throughput by allowing multiple instructions to occupy different execution stages concurrently. This project implements a simplified 64-bit RISC-V processor with a five-stage, in-order pipeline. The design is intended as an educational RTL implementation that demonstrates datapath organization, control generation, pipeline registers, hazard detection, and simulation-based verification.

The processor uses 32-bit instruction words and a 64-bit datapath. It implements a selected subset of RV64I instructions rather than the complete RISC-V specification.

## II. Design Objectives and Scope

The main objectives are:

1. Implement a five-stage pipelined processor using Verilog.
2. Separate instruction fetch, decode, execution, memory access, and write-back.
3. Support a practical subset of RV64I arithmetic, logical, memory, and branch instructions.
4. Resolve data dependencies using forwarding and load-use stall logic.
5. Handle taken branches by redirecting the program counter and flushing younger instructions.
6. Verify modules and integrated processor behavior using self-checking testbenches.

The implementation is a subset processor. It should not be interpreted as a complete or fully compliant RV64I implementation.

## III. Processor Architecture

The processor consists of a program counter, instruction memory, register file, immediate generator, control unit, ALU, data memory, pipeline registers, and hazard-management units.

### A. Five-Stage Pipeline

| Stage | Main operations |
|---|---|
| IF — Instruction Fetch | Read the instruction addressed by the program counter and calculate the sequential next address. |
| ID — Instruction Decode | Decode the instruction, read source registers, generate the immediate, and produce control signals. |
| EX — Execute | Perform ALU operations, calculate effective addresses, evaluate branch conditions, and select forwarded operands. |
| MEM — Memory Access | Read from or write to data memory when required. |
| WB — Write Back | Select the ALU result or loaded data and write the destination register. |

### B. Pipeline Organization

Instructions and their associated control/data values are transferred between stages through pipeline registers: IF/ID, ID/EX, EX/MEM, and MEM/WB.

```text
       +-----+     +-----+     +-----+     +------+     +-----+
       | IF  | --> | ID  | --> | EX  | --> | MEM  | --> | WB  |
       +-----+     +-----+     +-----+     +------+     +-----+
          |           |           |           |            |
         PC       Decode &     ALU and     Data         Register
                  Register     Branch      Memory       Write
                   Read        Logic       Access       Back
```

### C. Supported Instruction Subset

| Category | Instructions |
|---|---|
| Register-register arithmetic and logic | `ADD`, `SUB`, `AND`, `OR`, `XOR` |
| Register-register shifts | `SLL`, `SRL` |
| Immediate arithmetic and logic | `ADDI`, `ANDI`, `ORI`, `XORI` |
| Immediate shifts | `SLLI`, `SRLI` |
| Memory access | `LD`, `SD` |
| Conditional branches | `BEQ`, `BLT` (signed comparison) |

## IV. Hazard Management

Concurrent execution introduces dependencies and control-flow conflicts. The design includes the following mechanisms.

### A. Data Forwarding

The forwarding unit selects a more recent result from the EX/MEM or MEM/WB pipeline register when a source operand depends on an instruction that has not yet written its result to the register file. This reduces unnecessary pipeline stalls for supported dependencies.

### B. Load-Use Hazard

A load-use dependency occurs when an instruction immediately following a load requires the loaded value. Since the value is not available early enough for the dependent instruction's EX stage, the hazard detection unit holds the program counter and IF/ID register and inserts a bubble into ID/EX. The integrated testbench checks for the expected single load-use stall in its test program.

### C. Control Hazard

Branch decisions are resolved in the EX stage. When a branch is taken, the program counter is redirected to the branch target and younger instructions in the pipeline are flushed so that wrong-path instructions do not update architectural state.

## V. RTL Implementation

The RTL is organized by processor function and pipeline stage. The principal modules include:

| Module | Responsibility |
|---|---|
| ProgramCounter | Stores and updates the current instruction address. |
| InstructionMemory | Supplies instruction words to the fetch stage. |
| IF_ID, ID_EX, EX_MEM, MEM_WB | Hold values and control signals between pipeline stages. |
| ControlUnit | Generates control signals from the decoded instruction. |
| RegisterFile | Provides source operands and stores register results. |
| ImmediateGenerator | Extracts and extends instruction immediates. |
| ALU | Performs arithmetic, logical, and shift operations. |
| HazardDetectionUnit | Detects the load-use dependency and requests a stall. |
| ForwardingUnit | Selects forwarded source operands. |
| BranchUnit | Evaluates branch conditions and supports branch control. |
| DataMemory | Implements load and store data access. |
| Processor | Integrates the datapath and control modules. |

## VI. Verification Methodology

The repository contains unit-level testbenches and an integrated processor testbench under `tb/`. The test flow uses Icarus Verilog in Verilog-2001 mode.

The integrated program exercises arithmetic and logical instructions, shifts, memory operations, data dependencies, and conditional branches. The processor testbench checks final register and memory values, load-use stall behavior, branch-resolution activity, and the absence of architectural side effects from flushed wrong-path instructions.

Run the test suite from the repository root:

```sh
sh run_tests.sh
```

The script compiles and executes the available testbenches. A successful run is the evidence required to claim that the tests pass; results should not be inferred from the presence of testbench files alone.

## VII. Simulation and Waveform Analysis

The full-processor testbench is configured to produce a Value Change Dump (VCD) trace at:

```text
waveforms/tb_processor.vcd
```

After running the simulation, the waveform can be opened with a compatible viewer, for example:

```sh
surfer waveforms/tb_processor.vcd
```

Useful signals to inspect include the program counter, fetched instruction, pipeline-register contents, stall and flush controls, forwarding selections, ALU operands and result, branch decision, data-memory controls, and register write-back signals.

A waveform file is generated by executing the testbench. It is not included as a pre-generated result in this report.

## VIII. Program Assembly and Execution

The test program is maintained in `programs/program.s`; the corresponding instruction image is `programs/program.hex`. The assembly helper can be invoked from the repository root:

```sh
sh assemble.sh programs/program.s
```

The assembly flow requires the RISC-V GNU binutils tools expected by the script (`riscv64-elf-as`, `riscv64-elf-ld`, and `riscv64-elf-objcopy`). On macOS, the repository documents installation through Homebrew:

```sh
brew install riscv64-elf-binutils
```

Instruction memory loads the generated hexadecimal image. Run the simulation from the repository root so relative file paths resolve as expected.

## IX. Repository Organization

| Path | Description |
|---|---|
| `rtl/` | Processor RTL modules. |
| `tb/` | Unit-level and integrated testbenches. |
| `programs/program.s` | Assembly test program. |
| `programs/program.hex` | Instruction-memory image. |
| `scripts/` | Supporting scripts. |
| `waveforms/` | Destination for generated VCD traces. |
| `run_tests.sh` | Test compilation and execution entry point. |
| `assemble.sh` | Assembly-to-hex build helper. |

## X. Limitations and Future Work

The current design implements only the instruction subset listed in Section III. Further development could include expanding ISA coverage, adding exceptions and interrupts, improving parameterization, adding more extensive directed and randomized tests, and measuring performance using CPI and throughput metrics. Formal verification and synthesis on a target FPGA or ASIC flow would provide additional validation beyond RTL simulation.

## XI. Conclusion

This project demonstrates the organization of a five-stage, in-order RISC-V pipeline and the RTL mechanisms required to manage data and control hazards. Its modular implementation and self-checking testbenches provide a foundation for studying processor datapaths, pipeline control, and hardware verification.

## References

[1] A. Waterman and K. Asanović, Eds., *The RISC-V Instruction Set Manual, Volume I: Unprivileged Architecture*, RISC-V International.  
[2] IEEE, *IEEE Standard for Verilog Hardware Description Language*, IEEE Std 1364.  
[3] The Icarus Verilog Project, “Icarus Verilog,” project documentation and user guide.
