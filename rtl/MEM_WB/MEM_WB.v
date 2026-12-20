// Final pipeline register between memory access and write-back.
module MEM_WB (
    input  wire        clk,
    input  wire        reset,
    input  wire        valid_in,
    input  wire [63:0] memory_read_data_in,
    input  wire [63:0] alu_result_in,
    input  wire [4:0]  rd_in,
    input  wire        RegWrite_in,
    input  wire        MemToReg_in,
    output reg         valid_out,
    output reg  [63:0] memory_read_data_out,
    output reg  [63:0] alu_result_out,
    output reg  [4:0]  rd_out,
    output reg         RegWrite_out,
    output reg         MemToReg_out
);

    always @(posedge clk) begin
        if (reset) begin
            valid_out            <= 1'b0;
            memory_read_data_out <= 64'b0;
            alu_result_out       <= 64'b0;
            rd_out               <= 5'b0;
            RegWrite_out         <= 1'b0;
            MemToReg_out         <= 1'b0;
        end
        else if (valid_in) begin
            valid_out            <= 1'b1;
            memory_read_data_out <= memory_read_data_in;
            alu_result_out       <= alu_result_in;
            rd_out               <= rd_in;
            RegWrite_out         <= RegWrite_in;
            MemToReg_out         <= MemToReg_in;
        end
        else begin
            // A bubble carries no write-back side effect into the next cycle.
            valid_out            <= 1'b0;
            memory_read_data_out <= 64'b0;
            alu_result_out       <= 64'b0;
            rd_out               <= 5'b0;
            RegWrite_out         <= 1'b0;
            MemToReg_out         <= 1'b0;
        end
    end

endmodule
