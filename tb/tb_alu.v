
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

        A = 10;
        B = 5;

        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);
        // ADD
        ALUControl = 4'b0010;
        #10;

        // SUB
        ALUControl = 4'b0110;
        #10;

        // AND
        ALUControl = 4'b0000;
        #10;

        // OR
        ALUControl = 4'b0001;
        #10;

        // XOR
        ALUControl = 4'b0011;
        #10;

        // SLL
        ALUControl = 4'b0100;
        #10;

        // SRL
        ALUControl = 4'b0101;
        #10;

        // Test Zero
        A = 5;
        B = 5;
        ALUControl = 4'b0110;
        #10;

        $finish;

    end

endmodule
