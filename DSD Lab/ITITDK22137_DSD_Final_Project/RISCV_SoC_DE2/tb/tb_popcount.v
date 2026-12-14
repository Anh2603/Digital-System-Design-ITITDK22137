`timescale 1ns/1ps
// tb_popcount.v  Lab Exercise 10: the accelerator alone, directed corner cases and 1000 random words
module tb_popcount;
  reg clk = 1, reset = 1, valid = 0; reg [3:0] addr = 0; reg [31:0] wdata = 0; reg [3:0] wstrb = 0;
  wire ready; wire [31:0] rdata;
  popcount dut (clk, reset, valid, addr, wdata, wstrb, ready, rdata);
  always #5 clk = ~clk;
  task bus(input [3:0] a, input [31:0] d, input wr, output [31:0] q);
    begin @(negedge clk); valid = 1; addr = a; wdata = d; wstrb = wr ? 4'hF : 4'h0;
          @(posedge clk); while (!ready) @(posedge clk); q = rdata; #1 valid = 0; wstrb = 0; end
  endtask
  function [5:0] model(input [31:0] x); integer k; begin model = 0; for (k = 0; k < 32; k = k + 1) model = model + x[k]; end endfunction
  reg [31:0] q, v; integer i, errors = 0;
  initial begin
    #22 reset = 0;
    for (i = 0; i < 1004; i = i + 1) begin
      v = (i == 0) ? 0 : (i == 1) ? 32'hFFFFFFFF : (i == 2) ? 32'h80000001 : (i == 3) ? 32'h12345678 : $random;
      bus(4'h0, v, 1, q); bus(4'h4, 0, 0, q);
      if (q !== model(v)) begin errors = errors + 1; $display("MISMATCH %h: %0d", v, q); end
      if (i < 4) $display("popcount(%h) = %0d", v, q);
    end
    $display("1004 words, %0d errors", errors);
    if (errors == 0) $display("PASS tb_popcount"); else $display("FAIL tb_popcount");
    $finish;
  end
endmodule
