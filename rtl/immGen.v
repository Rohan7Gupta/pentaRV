// Immediate generator
`default_nettype none
`include "defines.v"

module immGen (
    input  wire [31:7] instrD,
    input  wire [2:0]  immSelD,
    output reg  [31:0] immD
);
    wire [31:0] Uimm = {instrD[31:12], 12'b0};                                              // U type
    wire [31:0] Iimm = {{21{instrD[31]}}, instrD[30:20]};                                   // I type
    wire [31:0] Simm = {{21{instrD[31]}}, instrD[30:25], instrD[11:7]};                     // S type
    wire [31:0] Bimm = {{20{instrD[31]}}, instrD[7], instrD[30:25], instrD[11:8], 1'b0};    // B type
    wire [31:0] Jimm = {{12{instrD[31]}}, instrD[19:12], instrD[20], instrD[30:25], instrD[24:21], 1'b0}; // jal
    wire [31:0] Zimm = {27'b0, instrD[19:15]};                                              // CSR uimm

    always @(*) begin
        case (immSelD)
            `IMM_I:  immD = Iimm;
            `IMM_U:  immD = Uimm;
            `IMM_S:  immD = Simm;
            `IMM_B:  immD = Bimm;
            `IMM_J:  immD = Jimm;
            `IMM_Z:  immD = Zimm;
            default: immD = 32'b0;
        endcase
    end
endmodule

`default_nettype wire
