`timescale 1ns/1ps

module tb_processor;
    reg clk;
    reg reset;
    integer load_stall_count;
    integer branch_count;
    integer taken_branch_count;
    integer i;

    Processor dut (
        .clk(clk),
        .reset(reset)
    );

    always #5 clk = ~clk;

    // Count the actual cycles in which front-end load-use stalling is active.
    always @(posedge clk) begin
        if (reset) begin
            load_stall_count <= 0;
            branch_count <= 0;
            taken_branch_count <= 0;
        end
        else begin
            if (dut.load_use_hazard)
                load_stall_count <= load_stall_count + 1;

            if (dut.idex_valid && (dut.idex_branch_eq || dut.idex_branch_lt))
                branch_count <= branch_count + 1;

            if (dut.branch_taken_effective)
                taken_branch_count <= taken_branch_count + 1;
        end
    end

    task check_register;
        input [4:0] register_number;
        input [63:0] expected_value;
        begin
            if (dut.register_file.registers[register_number] !== expected_value)
                $fatal(1, "x%0d mismatch: got %h expected %h", register_number,
                       dut.register_file.registers[register_number], expected_value);
        end
    endtask

    initial begin
        $dumpfile("waveforms/tb_processor.vcd");
        $dumpvars(0, tb_processor);

        clk = 1'b0;
        reset = 1'b1;

        // Data Memory has no reset-clear behavior, so initialize the test RAM.
        for (i = 0; i < 256; i = i + 1)
            dut.data_memory.memory[i] = 64'd0;

        repeat (2) @(posedge clk);
        #1;
        reset = 1'b0;

        // The program has no HALT instruction. Run long enough to drain it.
        repeat (80) @(posedge clk);
        #1;

        check_register(5'd0, 64'd0);
        check_register(5'd1, 64'd0);
        check_register(5'd2, 64'd21);
        check_register(5'd3, 64'd31);
        check_register(5'd4, 64'd52);
        check_register(5'd5, 64'd31);
        check_register(5'd6, 64'd21);
        check_register(5'd7, 64'd21);
        check_register(5'd8, 64'd0);
        check_register(5'd9, 64'd84);
        check_register(5'd10, 64'd2);
        check_register(5'd11, 64'd21);
        check_register(5'd12, 64'd5);
        check_register(5'd13, 64'd21);
        check_register(5'd14, 64'd22);
        check_register(5'd15, 64'd84);
        check_register(5'd16, 64'd42);
        check_register(5'd17, 64'd21);
        check_register(5'd18, 64'd42);
        check_register(5'd19, 64'd77);
        check_register(5'd20, 64'd77);
        check_register(5'd21, 64'd5);
        check_register(5'd22, 64'd5);
        check_register(5'd23, 64'd0);
        check_register(5'd24, 64'd0);
        check_register(5'd25, 64'd1);
        check_register(5'd26, 64'd7);
        check_register(5'd27, 64'd8);
        check_register(5'd28, 64'hFFFF_FFFF_FFFF_FFFF);
        check_register(5'd29, 64'd1);
        check_register(5'd30, 64'd0);
        check_register(5'd31, 64'd42);

        if (dut.data_memory.memory[0] !== 64'd21 ||
            dut.data_memory.memory[1] !== 64'd77 ||
            dut.data_memory.memory[2] !== 64'd0)
            $fatal(1, "Final data memory values are incorrect");

        if (load_stall_count !== 1)
            $fatal(1, "Expected exactly one load-use stall, observed %0d",
                   load_stall_count);

        if (branch_count !== 3 || taken_branch_count !== 2)
            $fatal(1, "Expected 3 resolved branches and 2 taken, observed %0d and %0d",
                   branch_count, taken_branch_count);

        $display("PASS tb_processor: registers, memory, forwarding, one load stall, and branches");
        $finish;
    end
endmodule
