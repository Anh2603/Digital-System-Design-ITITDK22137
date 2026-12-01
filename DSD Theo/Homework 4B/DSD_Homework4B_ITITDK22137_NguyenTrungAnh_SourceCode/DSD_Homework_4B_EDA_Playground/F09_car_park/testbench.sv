// DSD Homework 4B - F09
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_car_park;
 reg clk=0,reset=1;reg [1:0] ab=0;
 wire enter,leave,full;wire [7:0] count;
 car_park #(.CAP(12))dut(clk,reset,ab,enter,leave,count,full);
 always #5 clk=~clk;
 integer i,expected=0,errors=0,which;
 task step(input [1:0] sensor);
 begin @(negedge clk);ab=sensor;@(posedge clk);#1;end endtask
 task check;
 begin if(count!==expected || full!==(expected==12))begin
   errors=errors+1;$display("ERROR count=%0d expected=%0d",count,expected);
 end end endtask
 initial begin
  @(negedge clk);reset=0;
  for(i=0;i<180;i=i+1)begin
   which=$random & 3;
   if(which==0)begin // enter
    step(2'b10);step(2'b11);step(2'b01);
    step(2'b00);if(expected<12)expected=expected+1;
   end else if(which==1)begin // leave
    step(2'b01);step(2'b11);step(2'b10);
    step(2'b00);if(expected>0)expected=expected-1;
   end else if(which==2)begin // reverse entering
    step(2'b10);step(2'b11);step(2'b10);step(2'b00);
   end else begin // reverse exiting
    step(2'b01);step(2'b11);step(2'b01);step(2'b00);
   end
   check();
  end
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_car_park);
  end
endmodule
