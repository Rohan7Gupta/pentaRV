// PentaRV CLINT-compatible timer: msip, mtimecmp and mtime at the standard
// SiFive CLINT offsets. Word accesses only. mtime counts clock cycles.
//   base + 0x0000  msip      (bit 0)
//   base + 0x4000  mtimecmp  (low, high)
//   base + 0xBFF8  mtime     (low, high)
`default_nettype none

module clint (
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] offset,
    input  wire        we,
    input  wire [31:0] wdata,
    output reg  [31:0] rdata,
    output wire [63:0] mtime_out,
    output wire        msip,
    output wire        mtip
);
    reg        msip_r;
    reg [63:0] mtimecmp, mtime;

    always @(*) begin
        case (offset)
            16'h0000: rdata = {31'b0, msip_r};
            16'h4000: rdata = mtimecmp[31:0];
            16'h4004: rdata = mtimecmp[63:32];
            16'hBFF8: rdata = mtime[31:0];
            16'hBFFC: rdata = mtime[63:32];
            default:  rdata = 32'd0;
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            msip_r   <= 1'b0;
            mtimecmp <= {64{1'b1}};
            mtime    <= 64'd0;
        end else begin
            mtime <= mtime + 64'd1;
            if (we) begin
                case (offset)
                    16'h0000: msip_r          <= wdata[0];
                    16'h4000: mtimecmp[31:0]  <= wdata;
                    16'h4004: mtimecmp[63:32] <= wdata;
                    16'hBFF8: mtime[31:0]     <= wdata;
                    16'hBFFC: mtime[63:32]    <= wdata;
                    default: ;
                endcase
            end
        end
    end

    assign mtime_out = mtime;
    assign msip      = msip_r;
    assign mtip      = mtime >= mtimecmp;
endmodule

`default_nettype wire
