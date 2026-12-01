`timescale 1ns/1ps
interface add_if (input logic clk);
  logic rst_n;
  logic in_valid;
  logic [7:0] a,b;
  logic [8:0] sum;
  logic out_valid;
  clocking cb @(posedge clk);
`ifdef NO_OUTPUT_SKEW
    default input #1ns output #0;
`else
    default input #1ns output #2ns;
`endif
    output a, b, in_valid;
    input sum, out_valid;
  endclocking
  modport DUT(input clk, rst_n, in_valid, a,b, output sum,out_valid);
  modport TB(clocking cb, output rst_n);
endinterface
