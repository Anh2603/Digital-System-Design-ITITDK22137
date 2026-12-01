`timescale 1ns/1ps
interface fifo_if (input logic clk);
  logic rst_n;
  logic wr_en,rd_en;
  logic [7:0] din,dout;
  logic full,empty;
  logic [2:0] count;
  clocking cb @(posedge clk);
    default input #1step output #1ns;
    output wr_en,rd_en,din;
    input dout,full,empty,count;
  endclocking
  clocking mon_cb @(posedge clk);
    default input #1step;
    input wr_en,rd_en,din,dout,full,empty,count;
  endclocking
  modport DUT(input clk,rst_n,wr_en,rd_en,din,output dout,full,empty,count);
endinterface
