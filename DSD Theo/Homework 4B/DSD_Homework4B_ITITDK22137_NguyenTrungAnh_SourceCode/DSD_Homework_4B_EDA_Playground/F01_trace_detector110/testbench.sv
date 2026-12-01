// DSD Homework 4B - F01
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_trace;
 reg clk=0, reset=1, a=0; wire w;
 Detector110 dut(a,clk,reset,w);
 always #5 clk=~clk;
 reg [13:0] stream=14'b01101110011010;
 integer i, errors=0; reg [1:0] state_ref=0;
 function [1:0] step(input [1:0] q,input bitval);
  begin case(q)
   0:step=bitval?1:0; 1:step=bitval?2:0;
   2:step=bitval?2:3; 3:step=bitval?1:0;
  endcase end
 endfunction
 initial begin
  @(negedge clk); reset=0;
  for(i=13;i>=0;i=i-1) begin
   a=stream[i]; state_ref=step(state_ref,a);
   @(posedge clk); #1;
   if(dut.current!==state_ref || w!==(state_ref==3)) begin
    $display("ERROR clk=%0d state=%0d expected=%0d",13-i,dut.current,state_ref);
    errors=errors+1;
   end
   $display("clock=%0d a=%b state=%0d w=%b",13-i,a,dut.current,w);
   @(negedge clk);
  end
  if(errors==0) $display("*** PASS ***");
  else $display("*** FAIL *** errors=%0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_trace);
  end
endmodule
