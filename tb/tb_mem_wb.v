`timescale 1ns/1ps

module tb_mem_wb;
    reg clk;
    reg reset;
    reg MemRead;
    reg MemWrite;
    reg [63:0] address;
    reg [63:0] write_data;
    wire [63:0] read_data;

    reg valid_in;
    reg [63:0] memory_read_data_in;
    reg [63:0] alu_result_in;
    reg [4:0] rd_in;
    reg RegWrite_in;
    reg MemToReg_in;
    wire valid_out;
    wire [63:0] memory_read_data_out;
    wire [63:0] alu_result_out;
    wire [4:0] rd_out;
    wire RegWrite_out;
    wire MemToReg_out;
    integer i;

    DataMemory data_memory (
        .clk(clk), .reset(reset),
        .MemRead(MemRead), .MemWrite(MemWrite),
        .address(address), .write_data(write_data), .read_data(read_data)
    );

    MEM_WB mem_wb (
        .clk(clk), .reset(reset), .valid_in(valid_in),
        .memory_read_data_in(memory_read_data_in),
        .alu_result_in(alu_result_in), .rd_in(rd_in),
        .RegWrite_in(RegWrite_in), .MemToReg_in(MemToReg_in),
        .valid_out(valid_out),
        .memory_read_data_out(memory_read_data_out),
        .alu_result_out(alu_result_out), .rd_out(rd_out),
        .RegWrite_out(RegWrite_out), .MemToReg_out(MemToReg_out)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveforms/tb_mem_wb.vcd");
        $dumpvars(0, tb_mem_wb);

        clk = 1'b0;
        reset = 1'b1;
        MemRead = 1'b0;
        MemWrite = 1'b0;
        address = 64'd0;
        write_data = 64'd0;
        valid_in = 1'b0;
        memory_read_data_in = 64'd0;
        alu_result_in = 64'd0;
        rd_in = 5'd0;
        RegWrite_in = 1'b0;
        MemToReg_in = 1'b0;

        for (i = 0; i < 256; i = i + 1)
            data_memory.memory[i] = 64'd0;

        @(posedge clk);
        #1;
        if (valid_out !== 1'b0 || RegWrite_out !== 1'b0 || MemToReg_out !== 1'b0)
            $fatal(1, "MEM/WB reset check failed");

        // A reset must suppress a store, and memory itself is not reset-cleared.
        MemWrite = 1'b1;
        address = 64'd24;
        write_data = 64'h1234;
        @(posedge clk);
        #1;
        MemWrite = 1'b0;
        reset = 1'b0;
        MemRead = 1'b1;
        #1;
        if (read_data !== 64'd0)
            $fatal(1, "Data Memory wrote while reset was active");

        // Aligned store and combinational load.
        @(negedge clk);
        address = 64'd16;
        write_data = 64'h0123_4567_89AB_CDEF;
        MemWrite = 1'b1;
        MemRead = 1'b0;
        @(posedge clk);
        #1;
        MemWrite = 1'b0;
        MemRead = 1'b1;
        #1;
        if (read_data !== 64'h0123_4567_89AB_CDEF)
            $fatal(1, "Aligned Data Memory store/load check failed");

        // Misaligned stores are ignored and misaligned reads return zero.
        @(negedge clk);
        address = 64'd19;
        write_data = 64'hFFFF_FFFF_FFFF_FFFF;
        MemWrite = 1'b1;
        MemRead = 1'b0;
        @(posedge clk);
        #1;
        MemWrite = 1'b0;
        MemRead = 1'b1;
        #1;
        if (read_data !== 64'd0)
            $fatal(1, "Misaligned Data Memory access was not rejected");

        address = 64'd16;
        #1;
        if (read_data !== 64'h0123_4567_89AB_CDEF)
            $fatal(1, "Misaligned store changed an aligned memory word");

        // Addresses outside the 256-word array are also safe.
        address = 64'd2048;
        #1;
        if (read_data !== 64'd0)
            $fatal(1, "Out-of-range Data Memory read did not return zero");

        // Check MEM/WB captures a real instruction.
        @(negedge clk);
        valid_in = 1'b1;
        memory_read_data_in = 64'hCAFE;
        alu_result_in = 64'hBEEF;
        rd_in = 5'd9;
        RegWrite_in = 1'b1;
        MemToReg_in = 1'b1;
        @(posedge clk);
        #1;
        if (valid_out !== 1'b1 || memory_read_data_out !== 64'hCAFE ||
            alu_result_out !== 64'hBEEF || rd_out !== 5'd9 ||
            RegWrite_out !== 1'b1 || MemToReg_out !== 1'b1)
            $fatal(1, "MEM/WB capture check failed");

        // Invalid entries must become clean bubbles with no write controls.
        @(negedge clk);
        valid_in = 1'b0;
        RegWrite_in = 1'b1;
        MemToReg_in = 1'b1;
        @(posedge clk);
        #1;
        if (valid_out !== 1'b0 || memory_read_data_out !== 64'd0 ||
            alu_result_out !== 64'd0 || rd_out !== 5'd0 ||
            RegWrite_out !== 1'b0 || MemToReg_out !== 1'b0)
            $fatal(1, "MEM/WB bubble check failed");

        $display("PASS tb_mem_wb: Data Memory and MEM/WB checks");
        $finish;
    end
endmodule
