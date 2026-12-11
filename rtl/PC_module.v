// Program counter register. en = 0 holds the PC (stall).
`default_nettype none
`include "defines.v"

module PC_Module (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire [31:0] nextPC,
    output reg  [31:0] PC
);
    always @(posedge clk) begin
        if (rst)
            PC <= `RESET_PC;
        else if (en)
            PC <= nextPC;
    end
endmodule

`default_nettype wire
