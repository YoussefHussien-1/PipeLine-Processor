// Top-level wiring for the simple five-stage RV64 pipeline.
module Processor (
    input wire clk,
    input wire reset
);

    // IF stage
    wire [63:0] pc;
    wire [31:0] fetched_instruction;
    wire fetch_valid;
    wire if_id_valid;
    wire [63:0] if_id_pc;
    wire [31:0] if_id_instruction;

    // ID stage
    wire reg_write_id;
    wire mem_read_id;
    wire mem_write_id;
    wire mem_to_reg_id;
    wire alu_src_id;
    wire branch_eq_id;
    wire branch_lt_id;
    wire uses_rs1_id;
    wire uses_rs2_id;
    wire [3:0] alu_control_id;
    wire [4:0] rs1_id;
    wire [4:0] rs2_id;
    wire [4:0] rd_id;
    wire [63:0] read_data1_id;
    wire [63:0] read_data2_id;
    wire [63:0] immediate_id;
    wire load_use_hazard;

    // ID/EX pipeline register outputs
    wire idex_valid;
    wire [63:0] idex_pc;
    wire [63:0] idex_rs1_data;
    wire [63:0] idex_rs2_data;
    wire [63:0] idex_immediate;
    wire [4:0] idex_rs1;
    wire [4:0] idex_rs2;
    wire [4:0] idex_rd;
    wire idex_reg_write;
    wire idex_mem_read;
    wire idex_mem_write;
    wire idex_mem_to_reg;
    wire idex_alu_src;
    wire idex_branch_eq;
    wire idex_branch_lt;
    wire [3:0] idex_alu_control;

    // EX stage
    wire [1:0] ForwardA;
    wire [1:0] ForwardB;
    reg [63:0] forwarded_rs1;
    reg [63:0] forwarded_rs2;
    wire [63:0] alu_operand_b;
    wire [63:0] alu_result;
    wire alu_zero;
    wire branch_taken_from_unit;
    wire branch_taken_effective;
    wire [63:0] branch_target;

    // EX/MEM pipeline register outputs
    wire exmem_valid;
    wire [63:0] exmem_alu_result;
    wire [63:0] exmem_store_data;
    wire [4:0] exmem_rd;
    wire exmem_reg_write;
    wire exmem_mem_read;
    wire exmem_mem_write;
    wire exmem_mem_to_reg;

    // MEM and WB stages
    wire dmem_read_enable;
    wire dmem_write_enable;
    wire [63:0] memory_read_data;
    wire memwb_valid;
    wire [63:0] memwb_memory_read_data;
    wire [63:0] memwb_alu_result;
    wire [4:0] memwb_rd;
    wire memwb_reg_write;
    wire memwb_mem_to_reg;
    wire [63:0] wb_data;
    wire rf_write_enable;
    wire exmem_forward_enable;
    wire memwb_forward_enable;

    assign fetch_valid = (pc[63:10] == 54'b0) && (pc[1:0] == 2'b00);

    ProgramCounter program_counter (
        .clk(clk),
        .reset(reset),
        .pc_enable(!load_use_hazard),
        .redirect_valid(branch_taken_effective),
        .redirect_pc(branch_target),
        .pc(pc)
    );

    InstructionMemory instruction_memory (
        .address(pc),
        .instruction(fetched_instruction)
    );

    IF_ID if_id (
        .clk(clk),
        .reset(reset),
        .enable(!load_use_hazard),
        .flush(branch_taken_effective),
        .valid_in(fetch_valid),
        .pc_in(pc),
        .instruction_in(fetched_instruction),
        .valid_out(if_id_valid),
        .pc_out(if_id_pc),
        .instruction_out(if_id_instruction)
    );

    assign rs1_id = if_id_instruction[19:15];
    assign rs2_id = if_id_instruction[24:20];
    assign rd_id = if_id_instruction[11:7];

    ControlUnit control_unit (
        .instruction(if_id_instruction),
        .RegWrite(reg_write_id),
        .MemRead(mem_read_id),
        .MemWrite(mem_write_id),
        .MemToReg(mem_to_reg_id),
        .ALUSrc(alu_src_id),
        .BranchEQ(branch_eq_id),
        .BranchLT(branch_lt_id),
        .uses_rs1(uses_rs1_id),
        .uses_rs2(uses_rs2_id),
        .ALUControl(alu_control_id)
    );

    ImmediateGenerator immediate_generator (
        .instruction(if_id_instruction),
        .immediate(immediate_id)
    );

    RegisterFile register_file (
        .clk(clk),
        .reset(reset),
        .rs1(rs1_id),
        .rs2(rs2_id),
        .rd(memwb_rd),
        .write_data(wb_data),
        .RegWrite(rf_write_enable),
        .read_data1(read_data1_id),
        .read_data2(read_data2_id)
    );

    HazardDetectionUnit hazard_detection_unit (
        .ifid_valid(if_id_valid),
        .ifid_rs1(rs1_id),
        .ifid_rs2(rs2_id),
        .ifid_uses_rs1(uses_rs1_id),
        .ifid_uses_rs2(uses_rs2_id),
        .idex_valid(idex_valid),
        .idex_MemRead(idex_mem_read),
        .idex_rd(idex_rd),
        .load_use_hazard(load_use_hazard)
    );

    ID_EX id_ex (
        .clk(clk),
        .reset(reset),
        .flush(load_use_hazard || branch_taken_effective),
        .valid_in(if_id_valid),
        .pc_in(if_id_pc),
        .rs1_data_in(read_data1_id),
        .rs2_data_in(read_data2_id),
        .immediate_in(immediate_id),
        .rs1_in(rs1_id),
        .rs2_in(rs2_id),
        .rd_in(rd_id),
        .RegWrite_in(reg_write_id),
        .MemRead_in(mem_read_id),
        .MemWrite_in(mem_write_id),
        .MemToReg_in(mem_to_reg_id),
        .ALUSrc_in(alu_src_id),
        .BranchEQ_in(branch_eq_id),
        .BranchLT_in(branch_lt_id),
        .ALUControl_in(alu_control_id),
        .valid_out(idex_valid),
        .pc_out(idex_pc),
        .rs1_data_out(idex_rs1_data),
        .rs2_data_out(idex_rs2_data),
        .immediate_out(idex_immediate),
        .rs1_out(idex_rs1),
        .rs2_out(idex_rs2),
        .rd_out(idex_rd),
        .RegWrite_out(idex_reg_write),
        .MemRead_out(idex_mem_read),
        .MemWrite_out(idex_mem_write),
        .MemToReg_out(idex_mem_to_reg),
        .ALUSrc_out(idex_alu_src),
        .BranchEQ_out(idex_branch_eq),
        .BranchLT_out(idex_branch_lt),
        .ALUControl_out(idex_alu_control)
    );

    assign exmem_forward_enable = exmem_valid && exmem_reg_write;
    assign memwb_forward_enable = memwb_valid && memwb_reg_write;

    ForwardingUnit forwarding_unit (
        .rs1(idex_rs1),
        .rs2(idex_rs2),
        .exmem_rd(exmem_rd),
        .exmem_RegWrite(exmem_forward_enable),
        .exmem_MemRead(exmem_valid && exmem_mem_read),
        .memwb_rd(memwb_rd),
        .memwb_RegWrite(memwb_forward_enable),
        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    // Select the newest available value for each register operand.
    always @(*) begin
        case (ForwardA)
            2'b10: forwarded_rs1 = exmem_alu_result;
            2'b01: forwarded_rs1 = wb_data;
            default: forwarded_rs1 = idex_rs1_data;
        endcase

        case (ForwardB)
            2'b10: forwarded_rs2 = exmem_alu_result;
            2'b01: forwarded_rs2 = wb_data;
            default: forwarded_rs2 = idex_rs2_data;
        endcase
    end

    assign alu_operand_b = idex_alu_src ? idex_immediate : forwarded_rs2;

    ALU alu (
        .A(forwarded_rs1),
        .B(alu_operand_b),
        .ALUControl(idex_alu_control),
        .result(alu_result),
        .Zero(alu_zero)
    );

    BranchUnit branch_unit (
        .BranchEQ(idex_branch_eq),
        .BranchLT(idex_branch_lt),
        .operand_a(forwarded_rs1),
        .operand_b(forwarded_rs2),
        .instruction_pc(idex_pc),
        .immediate(idex_immediate),
        .branch_taken(branch_taken_from_unit),
        .branch_target(branch_target)
    );

    assign branch_taken_effective = idex_valid && branch_taken_from_unit;

    EX_MEM ex_mem (
        .clk(clk),
        .reset(reset),
        .valid_in(idex_valid),
        .alu_result_in(alu_result),
        .store_data_in(forwarded_rs2),
        .rd_in(idex_rd),
        .RegWrite_in(idex_reg_write),
        .MemRead_in(idex_mem_read),
        .MemWrite_in(idex_mem_write),
        .MemToReg_in(idex_mem_to_reg),
        .valid_out(exmem_valid),
        .alu_result_out(exmem_alu_result),
        .store_data_out(exmem_store_data),
        .rd_out(exmem_rd),
        .RegWrite_out(exmem_reg_write),
        .MemRead_out(exmem_mem_read),
        .MemWrite_out(exmem_mem_write),
        .MemToReg_out(exmem_mem_to_reg)
    );

    assign dmem_read_enable = exmem_valid && exmem_mem_read;
    assign dmem_write_enable = exmem_valid && exmem_mem_write;

    DataMemory data_memory (
        .clk(clk),
        .reset(reset),
        .MemRead(dmem_read_enable),
        .MemWrite(dmem_write_enable),
        .address(exmem_alu_result),
        .write_data(exmem_store_data),
        .read_data(memory_read_data)
    );

    MEM_WB mem_wb (
        .clk(clk),
        .reset(reset),
        .valid_in(exmem_valid),
        .memory_read_data_in(memory_read_data),
        .alu_result_in(exmem_alu_result),
        .rd_in(exmem_rd),
        .RegWrite_in(exmem_reg_write),
        .MemToReg_in(exmem_mem_to_reg),
        .valid_out(memwb_valid),
        .memory_read_data_out(memwb_memory_read_data),
        .alu_result_out(memwb_alu_result),
        .rd_out(memwb_rd),
        .RegWrite_out(memwb_reg_write),
        .MemToReg_out(memwb_mem_to_reg)
    );

    assign wb_data = memwb_mem_to_reg ? memwb_memory_read_data : memwb_alu_result;
    assign rf_write_enable = memwb_valid && memwb_reg_write;

endmodule
