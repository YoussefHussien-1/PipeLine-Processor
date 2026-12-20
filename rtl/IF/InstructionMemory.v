// Small instruction memory for simulation. Address is a byte address.
module InstructionMemory (
    input  wire [63:0] address,
    output wire [31:0] instruction
);

    reg [31:0] memory [0:255];
    reg [31:0] instruction_value;
    integer i;

    // Initialize unused locations to a harmless zero instruction, then load
    // the program image. Run the simulator from the project root.
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 32'b0;
        $readmemh("programs/program.hex", memory);
    end

    // The low two address bits must be zero and the PC must be in range.
    always @(*) begin
        instruction_value = 32'b0;
        if ((address[63:10] == 54'b0) && (address[1:0] == 2'b00))
            instruction_value = memory[address[9:2]];
    end

    assign instruction = instruction_value;

endmodule
