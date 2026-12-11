// PentaRV system: core + RAM + CLINT timer.
//
// Memory map
//   0x0000_0000 - 0x0003_FFFF   RAM, 256 KiB (code and data)
//   0x0200_0000 - 0x0200_FFFF   CLINT (word accesses only)
// Anything else raises an access fault.
`default_nettype none

module pentarv_soc #(
    parameter RAM_WORDS = 65536
) (
    input  wire clk,
    input  wire rst,
    input  wire irq_external
);
    localparam [31:0] RAM_BYTES = RAM_WORDS * 4;

    wire [31:0] imem_addr, imem_rdata;
    wire [31:0] dmem_addr, dmem_wdata, dmem_rdata;
    wire        dmem_re, dmem_we;
    wire [1:0]  dmem_size;
    wire [3:0]  dmem_wmask;
    wire [63:0] mtime;
    wire        msip, mtip;

    // address decode
    wire i_ram   = imem_addr < RAM_BYTES;
    wire d_ram   = dmem_addr < RAM_BYTES;
    wire d_clint = dmem_addr[31:16] == 16'h0200;

    wire imem_fault = !i_ram;
    wire dmem_fault = !(d_ram || (d_clint && dmem_size == 2'd2));

    wire [31:0] ram_irdata, ram_drdata, clint_rdata;

    pentarv_core u_core (
        .clk        (clk),
        .rst        (rst),
        .imem_addr  (imem_addr),
        .imem_rdata (imem_rdata),
        .imem_fault (imem_fault),
        .dmem_addr  (dmem_addr),
        .dmem_re    (dmem_re),
        .dmem_we    (dmem_we),
        .dmem_size  (dmem_size),
        .dmem_wmask (dmem_wmask),
        .dmem_wdata (dmem_wdata),
        .dmem_rdata (dmem_rdata),
        .dmem_fault (dmem_fault),
        .mtime      (mtime),
        .irq_msip   (msip),
        .irq_mtip   (mtip),
        .irq_meip   (irq_external)
    );

    ram #(.WORDS(RAM_WORDS)) u_ram (
        .clk    (clk),
        .iaddr  (imem_addr),
        .irdata (ram_irdata),
        .daddr  (dmem_addr),
        .dwe    (dmem_we && d_ram),
        .dwmask (dmem_wmask),
        .dwdata (dmem_wdata),
        .drdata (ram_drdata)
    );

    clint u_clint (
        .clk       (clk),
        .rst       (rst),
        .offset    (dmem_addr[15:0]),
        .we        (dmem_we && d_clint),
        .wdata     (dmem_wdata),
        .rdata     (clint_rdata),
        .mtime_out (mtime),
        .msip      (msip),
        .mtip      (mtip)
    );

    assign imem_rdata = i_ram ? ram_irdata : 32'd0;
    assign dmem_rdata = d_clint ? clint_rdata : d_ram ? ram_drdata : 32'd0;
endmodule

`default_nettype wire
