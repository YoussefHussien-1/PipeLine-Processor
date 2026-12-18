`timescale 1ns / 1ps

module tb_alu;

    reg [63:0] A;
    reg [63:0] B;
    reg [3:0] ALUControl;

    wire [63:0] result;
    wire Zero;

    ALU uut (
        .A(A),
        .B(B),
        .ALUControl(ALUControl),
        .result(result),
        .Zero(Zero)
    );

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);

        A = 64'd10;
        B = 64'd5;

        // Test 1: ADD
        ALUControl = 4'b0010;
        #10;

        if (result !== 64'd15 || Zero !== 1'b0)
            $fatal(1, "ALU ADD test failed");

        $display("PASS: ALU ADD");

        // Test 2: SUB
        ALUControl = 4'b0110;
        #10;

        if (result !== 64'd5 || Zero !== 1'b0)
            $fatal(1, "ALU SUB test failed");

        $display("PASS: ALU SUB");

        // Test 3: AND
        ALUControl = 4'b0000;
        #10;

        if (result !== 64'd0 || Zero !== 1'b1)
            $fatal(1, "ALU AND test failed");

        $display("PASS: ALU AND");

        // Test 4: OR
        ALUControl = 4'b0001;
        #10;

        if (result !== 64'd15 || Zero !== 1'b0)
            $fatal(1, "ALU OR test failed");

        $display("PASS: ALU OR");

        // Test 5: XOR
        ALUControl = 4'b0011;
        #10;

        if (result !== 64'd15 || Zero !== 1'b0)
            $fatal(1, "ALU XOR test failed");

        $display("PASS: ALU XOR");

        // Test 6: SLL
        ALUControl = 4'b0100;
        #10;

        if (result !== 64'd320 || Zero !== 1'b0)
            $fatal(1, "ALU SLL test failed");

        $display("PASS: ALU SLL");

        // Test 7: SRL
        ALUControl = 4'b0101;
        #10;

        if (result !== 64'd0 || Zero !== 1'b1)
            $fatal(1, "ALU SRL test failed");

        $display("PASS: ALU SRL");

        // Test 8: Zero flag when subtraction result is zero
        A = 64'd5;
        B = 64'd5;
        ALUControl = 4'b0110;
        #10;

        if (result !== 64'd0 || Zero !== 1'b1)
            $fatal(1, "ALU Zero flag test failed");

        $display("PASS: ALU Zero flag");

        $display("--------------------------------");
        $display("ALL ALU TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule