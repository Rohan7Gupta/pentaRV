// IF stage: PC, next-PC selection and the IF/ID pipeline register.
//
// Next PC, highest priority first:
//   redirectM  trap vector or mepc (from the MEM stage)
//   PCsrcE     taken branch / jump target, or PC+4 after fence.i (from EX)
//   stallF     hold
//   otherwise  PC + 4
`default_nettype none
`include "defines.v"

module fetch (
    input  wire        clk,
    input  wire        rst,
    input  wire        stallF,
    input  wire        stallD,
    input  wire        flushD,
    input  wire        PCsrcE,          // redirect from EX
    input  wire [31:0] PCtargetE,
    input  wire        redirectM,       // redirect from MEM
    input  wire [31:0] redirectPCM,
    input  wire [31:0] instrF,          // instruction memory read data
    input  wire        instrFaultF,     // instruction address not executable

    output wire [31:0] PCF,             // instruction memory address
    output reg         validD,
    output reg  [31:0] instrD,
    output reg  [31:0] PCD,
    output reg         fetchFaultD
);
    wire [31:0] PCplus4F = PCF + 32'd4;
    wire [31:0] nextPCF  = redirectM ? redirectPCM :
                           PCsrcE    ? PCtargetE   : PCplus4F;

    PC_Module pc (
        .clk    (clk),
        .rst    (rst),
        .en     (redirectM || PCsrcE || !stallF),
        .nextPC (nextPCF),
        .PC     (PCF)
    );

    // IF/ID pipeline register
    always @(posedge clk) begin
        if (rst || flushD) begin
            validD      <= 1'b0;
            instrD      <= 32'h0000_0013;      // nop
            PCD         <= 32'd0;
            fetchFaultD <= 1'b0;
        end else if (!stallD) begin
            validD      <= 1'b1;
            instrD      <= instrF;
            PCD         <= PCF;
            fetchFaultD <= instrFaultF;
        end
    end
endmodule

`default_nettype wire
