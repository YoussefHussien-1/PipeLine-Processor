
module ForwardingUnit (
    input  wire [4:0] rs1,
    input  wire [4:0] rs2,

    input  wire [4:0] exmem_rd,
    input  wire       exmem_RegWrite,
    input  wire       exmem_MemRead,

    input  wire [4:0] memwb_rd,
    input  wire       memwb_RegWrite,

    output reg [1:0] ForwardA,
    output reg [1:0] ForwardB
);

    always @(*) begin

        // Default: use original register values
        ForwardA = 2'b00;
        ForwardB = 2'b00;

        // Forwarding for ALU input A (rs1)

        if (exmem_RegWrite &&
            !exmem_MemRead &&
            (exmem_rd != 5'b00000) &&
            (exmem_rd == rs1)) begin

            ForwardA = 2'b10;

        end
        else if (memwb_RegWrite &&
                 (memwb_rd != 5'b00000) &&
                 (memwb_rd == rs1)) begin

            ForwardA = 2'b01;

        end


        // Forwarding for ALU input B (rs2)

        if (exmem_RegWrite &&
            !exmem_MemRead &&
            (exmem_rd != 5'b00000) &&
            (exmem_rd == rs2)) begin

            ForwardB = 2'b10;

        end
        else if (memwb_RegWrite &&
                 (memwb_rd != 5'b00000) &&
                 (memwb_rd == rs2)) begin

            ForwardB = 2'b01;

        end

    end

endmodule
