`timescale 1ns/1ps
package alu_types_pkg;
  typedef enum bit [1:0] {ADD = 2'd0, SUB = 2'd1, AND_OP = 2'd2, OR_OP = 2'd3} op_t;
endpackage

interface alu_if(input logic clk);
  import alu_types_pkg::*;
  logic rst_n;
  logic valid_in;
  logic [7:0] a, b;
  op_t op;
  logic valid_out;
  logic [8:0] result;

  // Default uses clocking blocks as specified in Lecture 10C/10A.
  // +define+PLAIN_VIF bypasses clocking blocks on affected Verilator builds.
`ifndef PLAIN_VIF
  clocking drv_cb @(negedge clk);
    default output #0;
    output valid_in, a, b, op;
  endclocking
  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst_n, valid_in, a, b, op, valid_out, result;
  endclocking
`endif

  modport dut(input clk, rst_n, valid_in, a, b, op,
              output valid_out, result);

`ifdef ENABLE_SVA
  // Extension L3. Enable by compiling with +define+ENABLE_SVA.
  // The ALU is registered: accepted input creates a valid response on next sample.
  p_valid_latency: assert property (
    @(posedge clk) disable iff (!rst_n) valid_in |=> valid_out
  ) else $error("SVA: valid_out must follow valid_in by one cycle");

  p_known_result: assert property (
    @(posedge clk) disable iff (!rst_n) valid_out |-> !$isunknown(result)
  ) else $error("SVA: result is unknown when valid_out is asserted");
`endif
endinterface
