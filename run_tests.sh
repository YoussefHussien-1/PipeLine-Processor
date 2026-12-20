#!/bin/sh
set -eu

project_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
test_build_dir="${TMPDIR:-/tmp}/pipelined_processor_tests"
mkdir -p "$test_build_dir" "$project_dir/waveforms"
cd "$project_dir"

run_test() {
    test_name=$1
    shift
    echo "=== $test_name ==="
    iverilog -g2001 -s "$test_name" -o "$test_build_dir/$test_name" "$@"
    vvp "$test_build_dir/$test_name"
}

run_test tb_if rtl/IF/InstructionMemory.v tb/tb_if.v
run_test tb_alu rtl/EX/ALU.v tb/tb_alu.v
run_test tb_control rtl/ID/ControlUnit.v tb/tb_control.v
run_test tb_forwarding rtl/EX/ForwardingUnit.v tb/tb_forwarding.v
run_test tb_ex_mem rtl/EX/EX_MEM.v tb/tb_ex_mem.v
run_test tb_hazard rtl/ID/HazardDetectionUnit.v tb/tb_hazard.v
run_test tb_register_file rtl/ID/RegisterFile.v tb/tb_register_file.v
run_test tb_immgen rtl/ID/ImmediateGenerator.v tb/tb_immgen.v
run_test tb_id_ex rtl/ID/ID_EX.v tb/tb_id_ex.v
run_test tb_pc_branch rtl/IF/ProgramCounter.v rtl/EX/BranchUnit.v tb/tb_pc_branch.v
run_test tb_if_id rtl/IF/IF_ID.v tb/tb_if_id.v
run_test tb_mem_wb rtl/MEM_WB/DataMemory.v rtl/MEM_WB/MEM_WB.v tb/tb_mem_wb.v

run_test tb_processor \
    rtl/IF/ProgramCounter.v \
    rtl/IF/InstructionMemory.v \
    rtl/IF/IF_ID.v \
    rtl/ID/RegisterFile.v \
    rtl/ID/ImmediateGenerator.v \
    rtl/ID/ControlUnit.v \
    rtl/ID/HazardDetectionUnit.v \
    rtl/ID/ID_EX.v \
    rtl/EX/ALU.v \
    rtl/EX/ForwardingUnit.v \
    rtl/EX/BranchUnit.v \
    rtl/EX/EX_MEM.v \
    rtl/MEM_WB/DataMemory.v \
    rtl/MEM_WB/MEM_WB.v \
    rtl/Processor.v \
    tb/tb_processor.v

echo "All tests passed."
