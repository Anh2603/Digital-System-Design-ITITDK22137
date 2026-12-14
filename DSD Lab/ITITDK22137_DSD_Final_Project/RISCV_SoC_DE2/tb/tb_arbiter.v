`timescale 1ns/1ps
// tb_arbiter.v  Lab Exercise 13: two random masters share one memory through bus_arbiter.
// Each master checks its own read data; the testbench checks that a granted transfer is never interrupted.
module tb_arbiter;
  reg clk = 1, reset = 1;
  reg m0_valid = 0, m1_valid = 0; reg [31:0] m0_addr = 0, m1_addr = 0, m0_wdata = 0, m1_wdata = 0; reg [3:0] m0_wstrb = 0, m1_wstrb = 0;
  wire m0_ready, m1_ready, valid; wire [31:0] m0_rdata, m1_rdata, addr, wdata; wire [3:0] wstrb;
  wire ready; wire [31:0] rdata;
  bus_arbiter dut (clk, reset, m0_valid, m0_addr, m0_wdata, m0_wstrb, m0_ready, m0_rdata,
                   m1_valid, m1_addr, m1_wdata, m1_wstrb, m1_ready, m1_rdata, valid, addr, wdata, wstrb, ready, rdata);
  ram #(.WORDS(256), .INIT("tb/ram_init.hex")) mem (clk, valid, addr, wdata, wstrb, ready, rdata);
  always #5 clk = ~clk;
  integer n0 = 0, n1 = 0, err = 0, i, both = 0;
  // master 0 writes words 0..63 then reads them back; master 1 does the same with words 64..127
  task master0; integer k; begin
    for (k = 0; k < 64; k = k + 1) begin
      @(negedge clk); m0_valid = 1; m0_addr = k * 4; m0_wdata = 32'hA000_0000 + k; m0_wstrb = 4'hF;
      @(posedge clk); while (!m0_ready) @(posedge clk); #1 m0_valid = 0; m0_wstrb = 0; n0 = n0 + 1;
    end
    for (k = 0; k < 64; k = k + 1) begin
      @(negedge clk); m0_valid = 1; m0_addr = k * 4;
      @(posedge clk); while (!m0_ready) @(posedge clk);
      if (m0_rdata !== 32'hA000_0000 + k) err = err + 1; #1 m0_valid = 0; n0 = n0 + 1;
    end
  end endtask
  task master1; integer k; begin
    for (k = 0; k < 64; k = k + 1) begin
      @(negedge clk); m1_valid = 1; m1_addr = 256 + k * 4; m1_wdata = 32'hB000_0000 + k; m1_wstrb = 4'hF;
      @(posedge clk); while (!m1_ready) @(posedge clk); #1 m1_valid = 0; m1_wstrb = 0; n1 = n1 + 1;
      if ($random & 1) @(negedge clk);              // random pauses
    end
    for (k = 0; k < 64; k = k + 1) begin
      @(negedge clk); m1_valid = 1; m1_addr = 256 + k * 4;
      @(posedge clk); while (!m1_ready) @(posedge clk);
      if (m1_rdata !== 32'hB000_0000 + k) err = err + 1; #1 m1_valid = 0; n1 = n1 + 1;
    end
  end endtask
  // the granted address must not change while a transfer waits for ready
  reg [31:0] held; reg pend = 0;
  always @(posedge clk) begin
    if (pend && addr !== held) err = err + 1;
    pend <= valid && !ready; held <= addr;
    if (m0_valid && m1_valid) both = both + 1;
  end
  initial begin
    $dumpfile("sim/tb_arbiter.vcd"); $dumpvars(0, tb_arbiter);
    #22 reset = 0;
    fork master0; master1; join
    $display("master 0: %0d transfers, master 1: %0d transfers, %0d cycles with both requesting", n0, n1, both);
    $display("errors (wrong data or grant changed during a transfer): %0d", err);
    if (err == 0 && n0 == 128 && n1 == 128) $display("PASS tb_arbiter"); else $display("FAIL tb_arbiter");
    $finish;
  end
endmodule
