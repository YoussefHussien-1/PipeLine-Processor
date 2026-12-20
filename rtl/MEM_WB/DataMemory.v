// 256-word data memory for LD and SD. Addresses are byte addresses.
module DataMemory (
    input  wire        clk,
    input  wire        reset,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [63:0] address,
    input  wire [63:0] write_data,
    output wire [63:0] read_data
);

    reg [63:0] memory [0:255];
    reg [63:0] read_data_value;

    // Loads read combinationally. Invalid or misaligned addresses return zero.
    always @(*) begin
        read_data_value = 64'b0;
        if (MemRead && (address[63:11] == 53'b0) &&
            (address[2:0] == 3'b000)) begin
            read_data_value = memory[address[10:3]];
        end
    end

    assign read_data = read_data_value;

    // Stores happen on the clock edge. Reset suppresses writes but does not
    // clear the entire memory array.
    always @(posedge clk) begin
        if (!reset && MemWrite && (address[63:11] == 53'b0) &&
            (address[2:0] == 3'b000)) begin
            memory[address[10:3]] <= write_data;
        end
    end

endmodule
