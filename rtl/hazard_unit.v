// PentaRV hazard unit: load-use stall and pipeline flushes.
//
// Results produced in MEM (loads and CSR reads) are "late": an instruction in
// decode that needs one of them while the producer is still in execute waits
// one cycle; afterwards the value is forwarded from writeback.
//
// Redirects come from two places:
//   MEM: trap entry and mret (older, highest priority)
//   EX : taken branch / jump, fence.i
`default_nettype none

module hazard_unit (
    // decode stage
    input  wire [4:0] rs1D,
    input  wire [4:0] rs2D,
    input  wire       usesRs1D,
    input  wire       usesRs2D,
    // execute stage
    input  wire       lateE,        // load or CSR instruction in EX
    input  wire       regWriteE,
    input  wire [4:0] rdE,
    input  wire       redirectE,
    // memory stage
    input  wire       redirectM,

    output wire       stallF,
    output wire       stallD,
    output wire       flushD,
    output wire       flushE,
    output wire       flushM
);
    wire loadUse = lateE && regWriteE && (rdE != 5'd0) &&
                   ((usesRs1D && rs1D == rdE) || (usesRs2D && rs2D == rdE));

    assign stallF = loadUse;
    assign stallD = loadUse;
    assign flushD = redirectE || redirectM;
    assign flushE = redirectE || redirectM || loadUse;
    assign flushM = redirectM;
endmodule

`default_nettype wire
