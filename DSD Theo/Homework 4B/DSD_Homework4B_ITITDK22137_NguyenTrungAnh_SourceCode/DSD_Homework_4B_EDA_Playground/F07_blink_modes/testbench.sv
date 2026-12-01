// DSD Homework 4B - F07
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_blink;
 reg clk=0,reset=1,btn=0;wire led;wire [1:0] mode;
 blink_modes #(.SLOW_T(8),.FAST_T(2))dut(clk,reset,btn,led,mode);
 always #5 clk=~clk;
 integer errors=0,i;reg previous;
 task press;begin @(negedge clk);btn=1;@(negedge clk);btn=0;end endtask
 task check_toggle(input integer ticks);
 begin previous=led;
  for(i=1;i<=ticks;i=i+1)begin @(posedge clk);#1;
   if(i<ticks && led!==previous)errors=errors+1;
  end
  if(led===previous)errors=errors+1;
 end endtask
 initial begin
  @(negedge clk);reset=0;
  if(led!==0)errors=errors+1;
  press();if(mode!==1)errors=errors+1;
  check_toggle(8);check_toggle(8);
  press();if(mode!==2)errors=errors+1;
  check_toggle(2);check_toggle(2);
  press();if(mode!==3 || led!==1)errors=errors+1;
  press();if(mode!==0 || led!==0)errors=errors+1;
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_blink);
  end
endmodule
