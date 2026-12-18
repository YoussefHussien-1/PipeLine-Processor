
module ALU (
    input  wire [63:0] A,
    input  wire [63:0] B,
    input  wire [3:0]  ALUControl,
    output reg  [63:0] result,
    output wire        Zero
);

    always @(*) begin
        result = 64'b0;

        case (ALUControl)
            4'b0000: result = A & B;       // AND
            4'b0001: result = A | B;       // OR
            4'b0010: result = A + B;       // ADD
            4'b0011: result = A ^ B;       // XOR
            4'b0100: result = A << B[5:0]; // SLL
            4'b0101: result = A >> B[5:0]; // SRL
            4'b0110: result = A - B;       // SUB

            default: result = 64'b0;
        endcase
    end

    assign Zero = (result == 64'b0);

endmodule
