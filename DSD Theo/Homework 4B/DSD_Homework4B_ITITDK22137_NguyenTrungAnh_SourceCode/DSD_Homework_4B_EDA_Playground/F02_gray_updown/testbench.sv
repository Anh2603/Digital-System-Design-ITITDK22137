// DSD Homework 4B - F02
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_gray2;
 reg clk=0,reset=1,en=0,up=1; wire [1:0] q;
 gray2 dut(clk,reset,en,up,q);
 always #5 clk=~clk;
 integer i,errors=0; reg [1:0] b=0,prev=0,expected;
 function [1:0] gray(input [1:0] x); gray=x^(x>>1); endfunction
 function integer popcount(input [1:0] x); popcount=x[0]+x[1]; endfunction
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<120;i=i+1) begin
   en=(i%7!=0); up=((i/12)%2==0);
   prev=gray(b);
   if(en) begin if(up) b=b+1'b1; else b=b-1'b1; end
   expected=gray(b);
   @(posedge clk);#1;
   if(q!==expected || popcount(q^prev)>(en?1:0)) begin
    $display("ERROR step=%0d q=%b expected=%b",i,q,expected);errors=errors+1;
   end
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_gray2);
  end
endmodule
