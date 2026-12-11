// Hazard unit: data forwarding, load-use stall and pipeline flushes.
//
// Forwarding into EX (ForwardAE / ForwardBE):
//   10  ALU result of the instruction in MEM
//   01  result of the instruction in WB
//   00  value read from the register file
//
// Loads and CSR reads produce their result in MEM ("late"). An instruction in
// ID that needs one while the producer is still in EX waits one cycle; the
// value then comes from WB.
//
// A divide in EX (mulDivBusyE) holds IF, ID and EX and sends bubbles into
// MEM until its result is ready.
//
// Redirects: MEM (trap entry, mret) flushes IF/ID, ID/EX and EX/MEM;
// EX (taken branch / jump, fence.i) flushes IF/ID and ID/EX.
// A flush always wins over a stall.
`default_nettype none

module hazard (
    // decode stage
    input  wire [4:0] rs1D,
    input  wire [4:0] rs2D,
    input  wire       usesRs1D,
    input  wire       usesRs2D,
    // execute stage
    input  wire [4:0] rs1E,
    input  wire [4:0] rs2E,
    input  wire [4:0] rdE,
    input  wire       RegWriteE,
    input  wire       lateE,          // load or CSR instruction in EX
    input  wire       PCsrcE,         // redirect from EX
    input  wire       mulDivBusyE,    // divide in EX not finished
    // memory stage
    input  wire [4:0] rdM,
    input  wire       RegWriteM,
    input  wire       redirectM,      // redirect from MEM
    // writeback stage
    input  wire [4:0] rdW,
    input  wire       RegWriteW,

    output wire [1:0] ForwardAE,
    output wire [1:0] ForwardBE,
    output wire       stallF,
    output wire       stallD,
    output wire       stallE,
    output wire       flushD,
    output wire       flushE,
    output wire       flushM
);
    assign ForwardAE = (RegWriteM && rdM != 5'h00 && rdM == rs1E) ? 2'b10 :
                       (RegWriteW && rdW != 5'h00 && rdW == rs1E) ? 2'b01 : 2'b00;

    assign ForwardBE = (RegWriteM && rdM != 5'h00 && rdM == rs2E) ? 2'b10 :
                       (RegWriteW && rdW != 5'h00 && rdW == rs2E) ? 2'b01 : 2'b00;

    wire loadUse = lateE && RegWriteE && (rdE != 5'h00) &&
                   ((usesRs1D && rs1D == rdE) || (usesRs2D && rs2D == rdE));

    // a divide in EX is not a late producer, so loadUse and mulDivBusyE are
    // never high together, and a divide never redirects (PCsrcE = 0)
    assign stallF = loadUse || mulDivBusyE;
    assign stallD = loadUse || mulDivBusyE;
    assign stallE = mulDivBusyE;
    assign flushD = PCsrcE || redirectM;
    assign flushE = PCsrcE || redirectM || loadUse;
    assign flushM = redirectM || mulDivBusyE;
endmodule

`default_nettype wire
