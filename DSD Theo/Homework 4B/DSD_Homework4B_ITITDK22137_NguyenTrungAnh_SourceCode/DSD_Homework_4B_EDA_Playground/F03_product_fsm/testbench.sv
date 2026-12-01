// DSD Homework 4B - F03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_odd1_even0;
 reg clk=0,reset=1,din=0;wire z;
 odd1_even0 dut(clk,reset,din,z);
 always #5 clk=~clk;
 integer i,n1=0,n0=0,errors=0;
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<300;i=i+1) begin
   din=$random & 1;
   if(din)n1=n1+1;else n0=n0+1;
   @(posedge clk);#1;
   if(z!==((n1%2==1)&&(n0%2==0)))begin
    errors=errors+1;$display("ERROR step=%0d",i);
   end
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_odd1_even0);
  end
endmodule
