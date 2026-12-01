// DSD Homework 4B - P04
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_regex;
 reg clk=0,reset=1,din=0;wire z;
 det_1_00p_1 dut(clk,reset,din,z);
 always #5 clk=~clk;
 reg [15:0] stream=16'b1001000110100001;
 integer i,zeros=-1,errors=0;reg ref_z;
 initial begin
  @(negedge clk);reset=0;
  for(i=15;i>=0;i=i-1)begin
   din=stream[i];
   ref_z=(din && zeros>=2);
   #1;if(z!==ref_z)begin errors=errors+1;$display("ERROR clock=%0d",15-i);end
   if(din)zeros=0;else if(zeros>=0)zeros=zeros+1;
   @(posedge clk);#1;@(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_regex);
  end
endmodule
