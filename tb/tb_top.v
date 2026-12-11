// PentaRV testbench.
//
// Plusargs
//   +hex=<file>        program image ($readmemh word file)      [required]
//   +trace=<file>      write the commit log (same format as tools/iss.py)
//   +tohost=<hex>      tohost address                             [3f000]
//   +timeout=<n>       cycle limit                                [500000]
//   +vcd=<file>        dump waveforms
//
// A test ends when it stores a non-zero value to tohost: 1 = PASS, otherwise
// FAIL with test number value >> 1 (riscv-tests convention).
`timescale 1ns / 1ps
`default_nettype none

module tb_top;
    reg clk = 1'b0;
    reg rst = 1'b1;
    always #5 clk = ~clk;

    pentarv_soc dut (
        .clk          (clk),
        .rst          (rst),
        .irq_external (1'b0)
    );

    reg [1023:0] hexfile, tracefile, vcdfile;
    reg [31:0]   tohost;
    integer      timeout, trace_fd, cycles, retired;
    reg          tracing, done;
    reg [31:0]   tohost_value;

    initial begin
        if (!$value$plusargs("hex=%s", hexfile)) begin
            $display("usage: +hex=<program.hex> [+trace=<log>] [+tohost=<hex>] [+timeout=<n>] [+vcd=<file>]");
            $finish;
        end
        if (!$value$plusargs("tohost=%h", tohost)) tohost = 32'h0003_F000;
        if (!$value$plusargs("timeout=%d", timeout)) timeout = 500000;
        tracing = $value$plusargs("trace=%s", tracefile);
        if (tracing) trace_fd = $fopen(tracefile, "w");
        if ($value$plusargs("vcd=%s", vcdfile)) begin
            $dumpfile(vcdfile);
            $dumpvars(0, tb_top);
        end
        // wait one time step so ram.v's zero-fill (also at time 0) has run;
        // otherwise the two initial blocks race and may wipe the program
        #1 $readmemh(hexfile, dut.u_ram.mem);
        cycles = 0;
        retired = 0;
        done = 1'b0;
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;
    end

    // ------------------------------------------------------------------ trace
    // One line per committed instruction (from WB) and per trap (from MEM).
    wire        validW   = dut.u_core.validW;
    wire [31:0] pcW      = dut.u_core.pcW;
    wire [31:0] instrW   = dut.u_core.instrW;
    wire        rwW      = dut.u_core.regWriteW;
    wire [4:0]  rdW      = dut.u_core.rdW;
    wire [31:0] resW     = dut.u_core.resultW;
    wire        ldW      = dut.u_core.memReadW;
    wire        stW      = dut.u_core.memWriteW;
    wire [31:0] addrW    = dut.u_core.addrW;
    wire [31:0] sdataW   = dut.u_core.storeDataW;
    wire [1:0]  sizeW    = instrW[13:12];

    wire        trapM    = dut.u_core.trapTakeM;
    wire        irqM     = dut.u_core.irqTakeM;
    wire [4:0]  causeM   = dut.u_core.trapCauseM;
    wire [31:0] epcM     = dut.u_core.pcM;
    wire [31:0] tvalM    = dut.u_core.trapTvalM;

    reg [31:0] sval;
    always @(posedge clk) begin
        if (!rst && !done) begin
            cycles = cycles + 1;
            if (validW) begin
                retired = retired + 1;
                if (tracing) begin
                    $fwrite(trace_fd, "%08x %08x", pcW, instrW);
                    if (rwW && rdW != 5'd0)
                        $fwrite(trace_fd, " x%02d %08x", rdW, resW);
                    if (ldW)
                        $fwrite(trace_fd, " ld %08x", addrW);
                    if (stW) begin
                        sval = (sizeW == 2'd0) ? {24'b0, sdataW[7:0]} :
                               (sizeW == 2'd1) ? {16'b0, sdataW[15:0]} : sdataW;
                        $fwrite(trace_fd, " st %08x %08x %0d", addrW, sval,
                                (sizeW == 2'd0) ? 1 : (sizeW == 2'd1) ? 2 : 4);
                    end
                    $fwrite(trace_fd, "\n");
                end
                // the store to tohost has now committed and been logged
                if (stW && addrW == tohost && sdataW != 32'd0)
                    finish_test(sdataW);
            end
            if (trapM && tracing && !done)
                $fwrite(trace_fd, "trap %08x %08x %08x\n", {irqM, 26'b0, causeM}, epcM, tvalM);
            if (!done && cycles >= timeout) begin
                $display("TIMEOUT after %0d cycles (pc %08x)", cycles, dut.u_core.pcF);
                done = 1'b1;
                if (tracing) $fclose(trace_fd);
                $finish;
            end
        end
    end

    task finish_test(input [31:0] value);
        begin
            done = 1'b1;
            if (value == 32'd1)
                $display("PASS  (%0d cycles, %0d instructions, CPI %0.2f)",
                         cycles, retired, retired ? cycles * 1.0 / retired : 0.0);
            else
                $display("FAIL  test %0d (%0d cycles)", value >> 1, cycles);
            if (tracing) $fclose(trace_fd);
            $finish;
        end
    endtask
endmodule

`default_nettype wire
