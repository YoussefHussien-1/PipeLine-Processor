
`timescale 1ns / 1ps

module tb_forwarding;

    reg [4:0] rs1, rs2;

    reg [4:0] exmem_rd;
    reg exmem_RegWrite, exmem_MemRead;

    reg [4:0] memwb_rd;
    reg memwb_RegWrite;

    wire [1:0] ForwardA, ForwardB;

    ForwardingUnit uut (
        .rs1(rs1),
        .rs2(rs2),

        .exmem_rd(exmem_rd),
        .exmem_RegWrite(exmem_RegWrite),
        .exmem_MemRead(exmem_MemRead),

        .memwb_rd(memwb_rd),
        .memwb_RegWrite(memwb_RegWrite),

        .ForwardA(ForwardA),
        .ForwardB(ForwardB)
    );

    initial begin

        $dumpfile("forwarding.vcd");
        $dumpvars(0, tb_forwarding);

        // Initial values
        rs1 = 5;
        rs2 = 6;

        exmem_rd = 0;
        exmem_RegWrite = 0;
        exmem_MemRead = 0;

        memwb_rd = 0;
        memwb_RegWrite = 0;

        #10;

        // Test 1: EX/MEM forwarding to A
        exmem_rd = 5;
        exmem_RegWrite = 1;
        exmem_MemRead = 0;

        #10;
        $display("Test 1: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        // Test 2: MEM/WB forwarding to B
        exmem_RegWrite = 0;
        memwb_rd = 6;
        memwb_RegWrite = 1;

        #10;
        $display("Test 2: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        // Test 3: EX/MEM has priority
        exmem_rd = 5;
        exmem_RegWrite = 1;
        memwb_rd = 5;
        memwb_RegWrite = 1;

        #10;
        $display("Test 3: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        // Test 4: Do not forward from EX/MEM Load
        exmem_rd = 5;
        exmem_RegWrite = 1;
        exmem_MemRead = 1;
        memwb_RegWrite = 0;

        #10;
        $display("Test 4: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        // Test 5: Never forward from x0
        rs1 = 0;
        exmem_rd = 0;
        exmem_MemRead = 0;
        memwb_rd = 0;
        memwb_RegWrite = 1;

        #10;
        $display("Test 5: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        // Test 6: Forward both inputs independently
        rs1 = 5;
        rs2 = 6;

        exmem_rd = 6;
        exmem_RegWrite = 1;
        exmem_MemRead = 0;

        memwb_rd = 5;
        memwb_RegWrite = 1;

        #10;
        $display("Test 6: ForwardA=%b, ForwardB=%b",
                 ForwardA, ForwardB);

        $display("--------------------------------");
        $display("Forwarding Unit Testbench Finished");
        $display("--------------------------------");

        $finish;

    end

endmodule
