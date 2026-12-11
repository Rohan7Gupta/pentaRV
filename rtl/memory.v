// MEM stage: data memory access (byte lanes and write mask), load/store
// exceptions, and the MEM/WB pipeline register. Loads are aligned and
// sign-extended in WB (writeback.v).
`default_nettype none
`include "defines.v"

module memory (
    input  wire        clk,
    input  wire        rst,
    input  wire        flushW,          // the instruction in MEM traps: bubble into WB
    input  wire        commitM,         // the instruction in MEM commits this cycle

    // from EX/MEM
    input  wire        validM,
    input  wire [31:0] PCM,
    input  wire [31:0] instrM,
    input  wire [4:0]  rdM,
    input  wire [31:0] ALUoutM,         // address for loads/stores
    input  wire [31:0] r2M,             // store data
    input  wire        RegWriteM,
    input  wire        MemtoRegM,
    input  wire        MemWriteM,
    input  wire [2:0]  strCtrlM,
    input  wire        IsCsrM,
    input  wire [31:0] csrRdataM,

    // data memory port
    output wire [31:0] mem_addr,
    output wire        mem_re,
    output wire        mem_we,
    output wire [1:0]  mem_size,        // 0 byte, 1 half, 2 word
    output wire [3:0]  mem_wmask,
    output wire [31:0] mem_wdata,
    input  wire [31:0] mem_rdata,
    input  wire        mem_fault,       // address not mapped for this size

    // load/store exception
    output reg         memExcM,
    output reg  [4:0]  memCauseM,

    // MEM/WB pipeline register
    output reg         validW,
    output reg  [31:0] PCW,
    output reg  [31:0] instrW,
    output reg  [4:0]  rdW,
    output reg         RegWriteW,
    output reg         MemtoRegW,
    output reg         MemWriteW,
    output reg  [2:0]  strCtrlW,
    output reg  [31:0] ALUoutW,         // ALU result, or CSR read value
    output reg  [31:0] ReadDataW,       // raw memory word
    output reg  [31:0] addrW,
    output reg  [31:0] r2W              // store data (for the trace)
);
    // store control
    wire mem_byteAccess     = strCtrlM[1:0] == 2'b00;
    wire mem_halfwordAccess = strCtrlM[1:0] == 2'b01;

    // The memory write mask:
    //    1111                     if writing a word
    //    0011 or 1100             if writing a halfword (depending on address bit 1)
    //    0001, 0010, 0100 or 1000 if writing a byte    (depending on address bits 1:0)
    assign mem_wmask = mem_byteAccess ?
                           (ALUoutM[1] ? (ALUoutM[0] ? 4'b1000 : 4'b0100) :
                                         (ALUoutM[0] ? 4'b0010 : 4'b0001)) :
                       mem_halfwordAccess ?
                           (ALUoutM[1] ? 4'b1100 : 4'b0011) :
                           4'b1111;

    // Store data: replicate the byte / halfword into every lane it may land in
    assign mem_wdata[ 7: 0] = r2M[7:0];
    assign mem_wdata[15: 8] = ALUoutM[0] ? r2M[7:0]  : r2M[15: 8];
    assign mem_wdata[23:16] = ALUoutM[1] ? r2M[7:0]  : r2M[23:16];
    assign mem_wdata[31:24] = ALUoutM[0] ? r2M[7:0]  :
                              ALUoutM[1] ? r2M[15:8] : r2M[31:24];

    assign mem_addr = ALUoutM;
    assign mem_size = strCtrlM[1:0];
    assign mem_re   = validM && MemtoRegM;
    assign mem_we   = commitM && MemWriteM;      // a trapping store never writes

    // load/store exceptions: misalignment is checked before access faults
    wire misaligned = (mem_halfwordAccess && ALUoutM[0]) ||
                      (strCtrlM[1:0] == 2'b10 && ALUoutM[1:0] != 2'b00);

    always @(*) begin
        memExcM   = 1'b0;
        memCauseM = 5'd0;
        if (MemtoRegM) begin
            if (misaligned)     begin memExcM = 1'b1; memCauseM = `CAUSE_LOAD_MISALIGNED;  end
            else if (mem_fault) begin memExcM = 1'b1; memCauseM = `CAUSE_LOAD_FAULT;       end
        end else if (MemWriteM) begin
            if (misaligned)     begin memExcM = 1'b1; memCauseM = `CAUSE_STORE_MISALIGNED; end
            else if (mem_fault) begin memExcM = 1'b1; memCauseM = `CAUSE_STORE_FAULT;      end
        end
    end

    // MEM/WB pipeline register
    always @(posedge clk) begin
        if (rst || flushW) begin
            validW    <= 1'b0;
            PCW       <= 32'd0;
            instrW    <= 32'h0000_0013;
            rdW       <= 5'd0;
            RegWriteW <= 1'b0;
            MemtoRegW <= 1'b0;
            MemWriteW <= 1'b0;
            strCtrlW  <= 3'b000;
            ALUoutW   <= 32'd0;
            ReadDataW <= 32'd0;
            addrW     <= 32'd0;
            r2W       <= 32'd0;
        end else begin
            validW    <= validM;
            PCW       <= PCM;
            instrW    <= instrM;
            rdW       <= rdM;
            RegWriteW <= RegWriteM;
            MemtoRegW <= MemtoRegM;
            MemWriteW <= MemWriteM;
            strCtrlW  <= strCtrlM;
            ALUoutW   <= IsCsrM ? csrRdataM : ALUoutM;
            ReadDataW <= mem_rdata;
            addrW     <= ALUoutM;
            r2W       <= r2M;
        end
    end
endmodule

`default_nettype wire
