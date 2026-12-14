`timescale 1ns/1ps
// tb_regfile.v  Lab Exercise 2: write every register, read back on both ports, x0 stays 0
module tb_regfile;
  reg clk = 1, we = 0; reg [4:0] ra1 = 0, ra2 = 0, wa = 0; reg [31:0] wd = 0;
  wire [31:0] rd1, rd2;
  regfile dut (clk, we, ra1, ra2, wa, wd, rd1, rd2);
  always #5 clk = ~clk;
  integer i, errors = 0;
  initial begin
    $dumpfile("sim/tb_regfile.vcd"); $dumpvars(0, tb_regfile);
    // write x0..x31 with a pattern (the write to x0 must be ignored)
    for (i = 0; i < 32; i = i + 1) begin
      @(negedge clk); we = 1; wa = i; wd = 32'h1000_0000 + i * 32'h0101_0101;
    end
    @(negedge clk); we = 0;
    // read all registers on both ports (asynchronous read: values are valid without a clock edge)
    for (i = 0; i < 32; i = i + 1) begin
      ra1 = i; ra2 = 31 - i; #1;
      if (rd1 !== (i == 0 ? 0 : 32'h1000_0000 + i * 32'h0101_0101)) begin errors = errors + 1; $display("MISMATCH rd1 x%0d = %h", i, rd1); end
      if (rd2 !== ((31 - i) == 0 ? 0 : 32'h1000_0000 + (31 - i) * 32'h0101_0101)) begin errors = errors + 1; $display("MISMATCH rd2 x%0d = %h", 31 - i, rd2); end
    end
    // write and read in the same cycle: the new value appears only after the rising edge
    @(negedge clk); ra1 = 9; we = 1; wa = 9; wd = 32'hCAFE_F00D; #1;
    $display("before the edge: x9 = %h (old value)", rd1);
    @(posedge clk); #1;
    $display("after the edge:  x9 = %h (new value)", rd1);
    if (rd1 !== 32'hCAFE_F00D) errors = errors + 1;
    we = 0;
    ra1 = 0; #1;
    if (rd1 !== 0) errors = errors + 1;
    $display("32 writes, 64 reads, x0 reads %h after a write of 10000000; errors: %0d", rd1, errors);
    if (errors == 0) $display("PASS tb_regfile"); else $display("FAIL tb_regfile");
    $finish;
  end
endmodule
