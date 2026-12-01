// DSD Homework 4B - F04
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_eq;
 reg clk=0,reset=1,din=0;wire zm,zo;
 eq_mealy a(clk,reset,din,zm);
 eq_moore b(clk,reset,din,zo);
 always #5 clk=~clk;
 integer i,errors=0;reg prev=0,has_prev=0,ref_equal;
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<240;i=i+1) begin
   din=$random & 1;
   ref_equal=has_prev && (din==prev);
   #1;
   if(zm!==ref_equal)begin errors=errors+1;$display("ERROR Mealy at %0d",i);end
   @(posedge clk);#1;
   if(zo!==ref_equal)begin errors=errors+1;$display("ERROR Moore at %0d",i);end
   prev=din;has_prev=1;
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_eq);
  end
endmodule
