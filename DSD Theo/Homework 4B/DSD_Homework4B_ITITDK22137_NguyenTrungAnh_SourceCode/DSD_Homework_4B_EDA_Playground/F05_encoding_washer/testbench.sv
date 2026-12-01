// DSD Homework 4B - F05
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_washer;
 reg clk=0,reset=1,start=0,full=0,tdone=0,empty=0;
 wire a,b,c,d,e,aa,bb,cc,dd,ee;
 washer_bin x(clk,reset,start,full,tdone,empty,a,b,c,d,e);
 washer_onehot y(clk,reset,start,full,tdone,empty,aa,bb,cc,dd,ee);
 always #5 clk=~clk;
 integer i,errors=0;
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<1000;i=i+1)begin
   {start,full,tdone,empty}=$random;
   #1;
   if({a,b,c,d,e}!=={aa,bb,cc,dd,ee})errors=errors+1;
   @(posedge clk);#1;
   if({a,b,c,d,e}!=={aa,bb,cc,dd,ee})errors=errors+1;
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_washer);
  end
endmodule
