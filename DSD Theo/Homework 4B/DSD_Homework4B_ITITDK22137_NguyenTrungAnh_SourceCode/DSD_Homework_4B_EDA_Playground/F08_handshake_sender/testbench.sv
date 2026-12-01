// DSD Homework 4B - F08
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_hs;
 reg clk=0,reset=1,start=0,ack=0;
 reg [7:0] send_data=0;wire req,busy;wire [7:0] data;
 hs_sender dut(clk,reset,start,send_data,ack,req,data,busy);
 always #5 clk=~clk;
 integer i,errors=0,delay_cycles;reg [7:0] held;
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<40;i=i+1)begin
   // Begin transaction while IDLE and ack=0.
   start=1;send_data=i;
   @(posedge clk);#1;
   if(!req || data!==i)errors=errors+1;
   held=data;start=0;
   delay_cycles=($random & 7)+1;
   repeat(delay_cycles)begin
    @(posedge clk);#1;
    if(!req || data!==held)errors=errors+1;
   end
   @(negedge clk);ack=1;
   @(posedge clk);#1;
   if(req || data!==held)errors=errors+1;
   repeat(($random & 3)+1)begin
    @(posedge clk);#1;if(req)errors=errors+1;
   end
   @(negedge clk);ack=0;
   @(posedge clk);#1;
   if(busy)errors=errors+1;
   @(negedge clk);
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_hs);
  end
endmodule
