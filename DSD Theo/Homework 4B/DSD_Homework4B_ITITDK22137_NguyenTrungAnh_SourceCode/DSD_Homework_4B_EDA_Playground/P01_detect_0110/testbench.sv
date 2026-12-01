// DSD Homework 4B - P01
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_0110;
 reg clk=0,reset=1,din=0;wire zm,zy;
 det0110_moore m(clk,reset,din,zm);
 det0110_mealy y(clk,reset,din,zy);
 always #5 clk=~clk;
 reg [3:0] history=0;integer seen=0,i,errors=0;
 reg expected;
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<2000;i=i+1)begin
   din=$random&1;
   expected=(seen>=3)&&({history[2:0],din}==4'b0110);
   #1;if(zy!==expected)errors=errors+1;
   @(posedge clk);#1;
   if(zm!==expected)errors=errors+1;
   history={history[2:0],din};if(seen<4)seen=seen+1;
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_0110);
  end
endmodule
