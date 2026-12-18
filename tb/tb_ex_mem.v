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

    // Clock generation: 10 ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("ex_mem.vcd");
        $dumpvars(0, tb_ex_mem);

        // Initial values
        reset = 0;

        valid_in = 1;

        alu_result_in = 64'd30;
        store_data_in = 64'd100;
        rd_in = 5'd5;

        RegWrite_in = 1;
        MemRead_in = 0;
        MemWrite_in = 0;
        MemToReg_in = 0;

        // Test 1: Normal instruction
        @(posedge clk);
        #1;

        if (valid_out !== 1'b1 ||
            alu_result_out !== 64'd30 ||
            store_data_out !== 64'd100 ||
            rd_out !== 5'd5 ||
            RegWrite_out !== 1'b1 ||
            MemRead_out !== 1'b0 ||
            MemWrite_out !== 1'b0 ||
            MemToReg_out !== 1'b0)
            $fatal(1, "EX_MEM Test 1 failed: Normal instruction");

        $display("PASS: EX_MEM normal instruction");

        // Test 2: Synchronous reset behavior
        @(negedge clk);
        reset = 1;

        // Outputs must remain unchanged before the next rising edge
        #1;

        if (valid_out !== 1'b1 ||
            alu_result_out !== 64'd30 ||
            store_data_out !== 64'd100 ||
            rd_out !== 5'd5)
            $fatal(1, "EX_MEM Test 2 failed: Reset was not synchronous");

        $display("PASS: Reset does not affect outputs before posedge");

        // Reset takes effect at the next rising edge
        @(posedge clk);
        #1;

        if (valid_out !== 1'b0 ||
            alu_result_out !== 64'd0 ||
            store_data_out !== 64'd0 ||
            rd_out !== 5'd0 ||
            RegWrite_out !== 1'b0 ||
            MemRead_out !== 1'b0 ||
            MemWrite_out !== 1'b0 ||
            MemToReg_out !== 1'b0)
            $fatal(1, "EX_MEM Test 3 failed: Reset outputs");

        $display("PASS: Synchronous reset clears all outputs");

        // Release reset
        @(negedge clk);
        reset = 0;

        // Test 3: Load instruction
        valid_in = 1;

        alu_result_in = 64'd200;
        store_data_in = 64'd0;
        rd_in = 5'd10;

        RegWrite_in = 1;
        MemRead_in = 1;
        MemWrite_in = 0;
        MemToReg_in = 1;

        @(posedge clk);
        #1;

        if (valid_out !== 1'b1 ||
            alu_result_out !== 64'd200 ||
            store_data_out !== 64'd0 ||
            rd_out !== 5'd10 ||
            RegWrite_out !== 1'b1 ||
            MemRead_out !== 1'b1 ||
            MemWrite_out !== 1'b0 ||
            MemToReg_out !== 1'b1)
            $fatal(1, "EX_MEM Test 4 failed: Load instruction");

        $display("PASS: EX_MEM Load instruction");

        // Test 4: Store instruction
        @(negedge clk);

        valid_in = 1;

        alu_result_in = 64'd300;
        store_data_in = 64'd500;
        rd_in = 5'd0;

        RegWrite_in = 0;
        MemRead_in = 0;
        MemWrite_in = 1;
        MemToReg_in = 0;

        @(posedge clk);
        #1;

        if (valid_out !== 1'b1 ||
            alu_result_out !== 64'd300 ||
            store_data_out !== 64'd500 ||
            rd_out !== 5'd0 ||
            RegWrite_out !== 1'b0 ||
            MemRead_out !== 1'b0 ||
            MemWrite_out !== 1'b1 ||
            MemToReg_out !== 1'b0)
            $fatal(1, "EX_MEM Test 5 failed: Store instruction");

        $display("PASS: EX_MEM Store instruction");


        // Test 5: Pipeline Bubble
        @(negedge clk);

        valid_in = 0;

        // Intentionally set control signals to 1
        RegWrite_in = 1;
        MemRead_in  = 1;
        MemWrite_in = 1;
        MemToReg_in = 1;

        // Set non-zero data inputs
        alu_result_in = 64'd999;
        store_data_in = 64'd888;
        rd_in = 5'd15;

        @(posedge clk);
        #1;

        if (valid_out !== 1'b0 ||
            RegWrite_out !== 1'b0 ||
            MemRead_out !== 1'b0 ||
            MemWrite_out !== 1'b0 ||
            MemToReg_out !== 1'b0 ||
            alu_result_out !== 64'b0 ||
            store_data_out !== 64'b0 ||
            rd_out !== 5'b0) begin

            $fatal(1, "FAIL: EX_MEM Bubble test");
        end

        $display("PASS: EX_MEM Bubble test");


        $display("PASS: EX_MEM Bubble update");

        $display("--------------------------------");
        $display("ALL EX_MEM TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule