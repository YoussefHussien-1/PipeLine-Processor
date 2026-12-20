`timescale 1ns/1ps

module tb_if;
    reg [63:0] address;
    wire [31:0] instruction;

    InstructionMemory dut (
        .address(address),
        .instruction(instruction)
    );

    initial begin
        $dumpfile("waveforms/tb_if.vcd");
        $dumpvars(0, tb_if);

        address = 64'd0;
        #1;
        if (instruction !== 32'h0000_0093)
            $fatal(1, "Instruction Memory did not fetch program word 0");

        address = 64'd4;
        #1;
        if (instruction !== 32'h0150_0113)
            $fatal(1, "Instruction Memory did not fetch program word 1");

        address = 64'd68;
        #1;
        if (instruction !== 32'h0000_B883)
            $fatal(1, "Instruction Memory did not fetch program word 17");

        // Misaligned and out-of-range addresses must return a safe zero word.
        address = 64'd3;
        #1;
        if (instruction !== 32'b0)
            $fatal(1, "Instruction Memory accepted a misaligned address");

        address = 64'd1024;
        #1;
        if (instruction !== 32'b0)
            $fatal(1, "Instruction Memory did not guard an out-of-range address");

        $display("PASS tb_if: instruction fetch and address checks");
        $finish;
    end
endmodule
