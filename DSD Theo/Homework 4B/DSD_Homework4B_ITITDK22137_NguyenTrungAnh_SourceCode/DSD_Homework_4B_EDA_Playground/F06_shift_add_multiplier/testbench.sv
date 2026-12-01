// DSD Homework 4B - F06
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_mult4;
 reg clk=0,reset=1,start=0;reg [3:0] a=0,b=0;
 wire [7:0] product;wire done;
 mult4 dut(clk,reset,start,a,b,product,done);
 always #5 clk=~clk;
 integer x,y,cycles,errors=0;
 initial begin
  @(negedge clk);reset=0;
  for(x=0;x<16;x=x+1)for(y=0;y<16;y=y+1)begin
   a=x;b=y;start=1;
   @(posedge clk);#1;start=0;cycles=0;
   while(!done && cycles<20)begin @(posedge clk);#1;cycles=cycles+1;end
   if(!done||product!==(x*y)||cycles!=8)begin
    errors=errors+1;
    $display("ERROR a=%0d b=%0d product=%0d cycles=%0d",x,y,product,cycles);
   end
   @(posedge clk);#1;@(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_mult4);
  end
endmodule
