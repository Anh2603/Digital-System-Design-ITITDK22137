`timescale 1ns/1ps
// Exercise 11 interface: separate driving and monitoring clocking blocks.
interface alu_if(input logic clk);
  logic rst_n;
  logic valid_in;
  logic [7:0] a,b;
  logic [1:0] op;
  logic valid_out;
  logic [8:0] result;
  clocking drv_cb @(posedge clk);
    default input #1step output #1ns;
    output valid_in,a,b,op;
  endclocking
  clocking mon_cb @(posedge clk);
    default input #1step;
    input valid_in,a,b,op,valid_out,result;
  endclocking
  modport DUT(input clk,rst_n,valid_in,a,b,op,output valid_out,result);
endinterface
