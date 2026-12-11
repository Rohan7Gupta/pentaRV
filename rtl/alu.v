//This alu is used for execute, branch, jump, load & store
//
// A single 33-bit subtraction gives SUB and every comparison (SLT, SLTU and
// all six branch conditions), and a single right shifter does both shift
// directions by reversing the operand for left shifts (tricks borrowed from
// swapforth/J1). For branches the operands are rs1 and rs2 and aluOP is
// {1'b0, funct3}; branch = 1 when the condition holds.
`default_nettype none
`include "defines.v"

module alu (
    input  wire [31:0] aluIn1,
    input  wire [31:0] aluIn2,
    input  wire [3:0]  aluOP,
    output reg  [31:0] aluOut,
    output reg         branch
);
    wire [31:0] aluPlus = aluIn1 + aluIn2;

    // aluMinus = aluIn1 - aluIn2 in 33 bits; bit 32 is set when aluIn1 < aluIn2 (unsigned)
    wire [32:0] aluMinus = {1'b1, ~aluIn2} + {1'b0, aluIn1} + 33'b1;
    wire        LT  = (aluIn1[31] ^ aluIn2[31]) ? aluIn1[31] : aluMinus[32];
    wire        LTU = aluMinus[32];
    wire        EQ  = (aluMinus[31:0] == 32'b0);

    // Flip a 32 bit word. Used by the shifter (a single shifter for left and right shifts)
    function [31:0] flip32;
        input [31:0] x;
        flip32 = {x[ 0], x[ 1], x[ 2], x[ 3], x[ 4], x[ 5], x[ 6], x[ 7],
                  x[ 8], x[ 9], x[10], x[11], x[12], x[13], x[14], x[15],
                  x[16], x[17], x[18], x[19], x[20], x[21], x[22], x[23],
                  x[24], x[25], x[26], x[27], x[28], x[29], x[30], x[31]};
    endfunction

    wire [31:0] shifter_in = (aluOP == `SLL) ? flip32(aluIn1) : aluIn1;
    // 33-bit arithmetic shift: the extra top bit is the sign for SRA, 0 otherwise
    wire [32:0] shifted    = $signed({aluOP[3] & aluIn1[31], shifter_in}) >>> aluIn2[4:0];
    wire [31:0] shifter    = shifted[31:0];
    wire [31:0] leftshift  = flip32(shifter);

    always @(*) begin
        case (aluOP)
            `ADD, `jal_jalr: aluOut = aluPlus;
            `SUB:            aluOut = aluMinus[31:0];
            `SLL:            aluOut = leftshift;
            `SLT:            aluOut = {31'b0, LT};
            `SLTU:           aluOut = {31'b0, LTU};
            `XOR:            aluOut = aluIn1 ^ aluIn2;
            `SRL, `SRA:      aluOut = shifter;
            `OR:             aluOut = aluIn1 | aluIn2;
            `AND:            aluOut = aluIn1 & aluIn2;
            default:         aluOut = aluPlus;
        endcase
    end

    // The predicate for branch instructions
    always @(*) begin
        case (aluOP)
            `BEQ:      branch = EQ;
            `BNE:      branch = !EQ;
            `BLT:      branch = LT;
            `BGE:      branch = !LT;
            `BLTU:     branch = LTU;
            `BGEU:     branch = !LTU;
            `jal_jalr: branch = 1'b1;
            default:   branch = 1'b0;
        endcase
    end
endmodule

`default_nettype wire
