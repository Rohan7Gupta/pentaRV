// Unified memory model: one instruction read port and one data read/write port.
// Reads are combinational (as in the textbook pipeline). The FPGA version will
// use synchronous block RAM; see the FPGA milestone in the spec.
`default_nettype none

module MEM #(
    parameter WORDS = 65536            // 256 KiB
) (
    input  wire        clk,
    // instruction port
    input  wire [31:0] iaddr,
    output wire [31:0] irdata,
    // data port
    input  wire [31:0] daddr,
    input  wire        dwe,
    input  wire [3:0]  dwmask,
    input  wire [31:0] dwdata,
    output wire [31:0] drdata
);
    localparam AW = $clog2(WORDS);

    reg [31:0] mem [0:WORDS-1];

    integer i;
    initial begin
        for (i = 0; i < WORDS; i = i + 1)
            mem[i] = 32'd0;
    end

    wire [AW-1:0] iidx = iaddr[AW+1:2];
    wire [AW-1:0] didx = daddr[AW+1:2];

    assign irdata = mem[iidx];
    assign drdata = mem[didx];

    always @(posedge clk) begin
        if (dwe) begin
            if (dwmask[0]) mem[didx][7:0]   <= dwdata[7:0];
            if (dwmask[1]) mem[didx][15:8]  <= dwdata[15:8];
            if (dwmask[2]) mem[didx][23:16] <= dwdata[23:16];
            if (dwmask[3]) mem[didx][31:24] <= dwdata[31:24];
        end
    end
endmodule

`default_nettype wire
