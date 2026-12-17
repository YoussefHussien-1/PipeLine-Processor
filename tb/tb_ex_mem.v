
`timescale 1ns / 1ps

module tb_ex_mem;

    reg clk;
    reg reset;

    reg valid_in;

    reg [63:0] alu_result_in;
    reg [63:0] store_data_in;
    reg [4:0] rd_in;

    reg RegWrite_in;
    reg MemRead_in;
    reg MemWrite_in;
    reg MemToReg_in;

    wire valid_out;

    wire [63:0] alu_result_out;
    wire [63:0] store_data_out;
    wire [4:0] rd_out;

    wire RegWrite_out;
    wire MemRead_out;
    wire MemWrite_out;
    wire MemToReg_out;

    EX_MEM uut (
        .clk(clk),
        .reset(reset),

        .valid_in(valid_in),

        .alu_result_in(alu_result_in),
        .store_data_in(store_data_in),
        .rd_in(rd_in),

        .RegWrite_in(RegWrite_in),
        .MemRead_in(MemRead_in),
        .MemWrite_in(MemWrite_in),
        .MemToReg_in(MemToReg_in),

        .valid_out(valid_out),

        .alu_result_out(alu_result_out),
        .store_data_out(store_data_out),
        .rd_out(rd_out),

        .RegWrite_out(RegWrite_out),
        .MemRead_out(MemRead_out),
        .MemWrite_out(MemWrite_out),
        .MemToReg_out(MemToReg_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("ex_mem.vcd");
        $dumpvars(0, tb_ex_mem);

        // Test 1: Reset
        reset = 1;

        valid_in = 0;
        alu_result_in = 0;
        store_data_in = 0;
        rd_in = 0;

        RegWrite_in = 0;
        MemRead_in = 0;
        MemWrite_in = 0;
        MemToReg_in = 0;

        #10;
        reset = 0;

        // Test 2: Normal instruction
        valid_in = 1;

        alu_result_in = 64'd30;
        store_data_in = 64'd100;
        rd_in = 5'd5;

        RegWrite_in = 1;
        MemRead_in = 0;
        MemWrite_in = 0;
        MemToReg_in = 0;

        #10;

        // Test 3: Load instruction
        valid_in = 1;

        alu_result_in = 64'd200;
        store_data_in = 64'd0;
        rd_in = 5'd10;

        RegWrite_in = 1;
        MemRead_in = 1;
        MemWrite_in = 0;
        MemToReg_in = 1;

        #10;

        // Test 4: Store instruction
        valid_in = 1;

        alu_result_in = 64'd300;
        store_data_in = 64'd500;
        rd_in = 5'd0;

        RegWrite_in = 0;
        MemRead_in = 0;
        MemWrite_in = 1;
        MemToReg_in = 0;

        #10;

        // Test 5: Bubble
        valid_in = 0;

        alu_result_in = 64'd999;
        store_data_in = 64'd888;
        rd_in = 5'd15;

        RegWrite_in = 1;
        MemRead_in = 1;
        MemWrite_in = 1;
        MemToReg_in = 1;

        #10;

        $display("EX_MEM Testbench Finished");
        $finish;

    end

endmodule
