// DSD Homework 4B - F10
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_uart_rx;
 localparam CPB=16;
 reg clk=0,reset=1,rx=1;wire [7:0] data;wire valid,ferr;
 uart_rx #(.CPB(CPB))dut(clk,reset,rx,data,valid,ferr);
 always #5 clk=~clk;
 integer errors=0,n_valid=0,n_ferr=0,i;
 reg [7:0] expected [0:21];
 always @(posedge clk)begin #1;
  if(valid)begin
   if(n_valid>=22 || data!==expected[n_valid])begin
    errors=errors+1;$display("ERROR UART data=%h index=%0d",data,n_valid);
   end
   n_valid=n_valid+1;
  end
  if(ferr)n_ferr=n_ferr+1;
 end
 task send(input [7:0] value,input stop_ok);
 integer bitn;
 begin
  @(negedge clk);rx=0;repeat(CPB)@(negedge clk);
  for(bitn=0;bitn<8;bitn=bitn+1)begin
   rx=value[bitn];repeat(CPB)@(negedge clk);
  end
  rx=stop_ok;repeat(CPB)@(negedge clk);
  rx=1;repeat(CPB)@(negedge clk);
 end endtask
 initial begin
  for(i=0;i<22;i=i+1)expected[i]=i*11+3;
  repeat(3)@(negedge clk);reset=0;
  for(i=0;i<22;i=i+1)send(expected[i],1);
  // Two-cycle low pulse is shorter than half a bit: must be ignored.
  rx=0;repeat(2)@(negedge clk);rx=1;repeat(2*CPB)@(negedge clk);
  send(8'hA5,0);repeat(2*CPB)@(negedge clk);
  if(n_valid!=22 || n_ferr!=1)errors=errors+1;
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_uart_rx);
  end
endmodule
