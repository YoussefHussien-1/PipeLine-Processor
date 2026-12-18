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

        if (ForwardA !== 2'b10 || ForwardB !== 2'b00)
            $fatal(1, "Forwarding Test 1 failed: EX/MEM to A");

        $display("PASS: EX/MEM forwarding to A");

        // Test 2: MEM/WB forwarding to B
        exmem_RegWrite = 0;
        memwb_rd = 6;
        memwb_RegWrite = 1;

        #10;

        if (ForwardA !== 2'b00 || ForwardB !== 2'b01)
            $fatal(1, "Forwarding Test 2 failed: MEM/WB to B");

        $display("PASS: MEM/WB forwarding to B");

        // Test 3: EX/MEM has priority over MEM/WB
        exmem_rd = 5;
        exmem_RegWrite = 1;
        exmem_MemRead = 0;

        memwb_rd = 5;
        memwb_RegWrite = 1;

        #10;

        if (ForwardA !== 2'b10 || ForwardB !== 2'b00)
            $fatal(1, "Forwarding Test 3 failed: Priority");

        $display("PASS: EX/MEM priority");

        // Test 4: Do not forward from EX/MEM Load
        exmem_rd = 5;
        exmem_RegWrite = 1;
        exmem_MemRead = 1;

        memwb_RegWrite = 0;

        #10;

        if (ForwardA !== 2'b00 || ForwardB !== 2'b00)
            $fatal(1, "Forwarding Test 4 failed: Load forwarding");

        $display("PASS: No forwarding from EX/MEM Load");

        // Test 5: Never forward from x0
        rs1 = 0;
        rs2 = 0;

        exmem_rd = 0;
        exmem_MemRead = 0;

        memwb_rd = 0;
        memwb_RegWrite = 1;

        #10;

        if (ForwardA !== 2'b00 || ForwardB !== 2'b00)
            $fatal(1, "Forwarding Test 5 failed: x0");

        $display("PASS: No forwarding from x0");

        // Test 6: Forward both inputs independently
        rs1 = 5;
        rs2 = 6;

        exmem_rd = 6;
        exmem_RegWrite = 1;
        exmem_MemRead = 0;

        memwb_rd = 5;
        memwb_RegWrite = 1;

        #10;

        if (ForwardA !== 2'b01 || ForwardB !== 2'b10)
            $fatal(1, "Forwarding Test 6 failed: Independent forwarding");

        $display("PASS: Independent forwarding");

        // Test 7: No forwarding when RegWrite is disabled
        exmem_RegWrite = 0;
        memwb_RegWrite = 0;

        #10;

        if (ForwardA !== 2'b00 || ForwardB !== 2'b00)
            $fatal(1, "Forwarding Test 7 failed: RegWrite disabled");

        $display("PASS: No forwarding when RegWrite is disabled");

        $display("--------------------------------");
        $display("ALL FORWARDING TESTS PASSED");
        $display("--------------------------------");

        $finish;

    end

endmodule