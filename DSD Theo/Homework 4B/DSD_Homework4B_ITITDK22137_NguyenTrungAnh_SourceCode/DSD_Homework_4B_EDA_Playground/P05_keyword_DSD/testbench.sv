// DSD Homework 4B - P05
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_dsd;
 reg clk=0,reset=1,valid=0;reg [7:0] ch=0;
 wire match;det_dsd dut(clk,reset,ch,valid,match);
 always #5 clk=~clk;
 integer i,errors=0,hits=0;
 reg [7:0] last1=0,last2=0,character;
 reg [1:0] state_before_idle;
 reg have1=0,have2=0,expected;
 reg [7:0] stimulus [0:19];
 initial begin
  // xDSDSDzDDSDqDSSDSDDS has 20 chars.
  stimulus[0]="x";stimulus[1]="D";stimulus[2]="S";
  stimulus[3]="D";stimulus[4]="S";stimulus[5]="D";
  stimulus[6]="z";stimulus[7]="D";stimulus[8]="D";
  stimulus[9]="S";stimulus[10]="D";stimulus[11]="q";
  stimulus[12]="D";stimulus[13]="S";stimulus[14]="S";
  stimulus[15]="D";stimulus[16]="S";stimulus[17]="D";
  stimulus[18]="D";stimulus[19]="S";
  repeat(2)@(negedge clk);reset=0;
  for(i=0;i<2020;i=i+1)begin
   if(i<20)character=stimulus[i];
   else case(($random & 32'h7fffffff)%3)
    0:character="D"; 1:character="S";default:character="x";
   endcase
   valid=1;ch=character;
   expected=have2 && last2=="D" && last1=="S" && ch=="D";
   @(posedge clk);#1;
   if(match!==expected)errors=errors+1;
   if(expected && i<20)hits=hits+1;
   last2=last1;last1=character;
   if(!have1)have1=1;else have2=1;
   @(negedge clk);
   // Invalid cycles must not advance the FSM or produce a match.
   if(i%17==0)begin
    valid=0; ch="x"; state_before_idle=dut.state;
    @(posedge clk);#1;
    if(dut.state!==state_before_idle || match!==0)errors=errors+1;
    @(negedge clk);
   end
  end
  if(hits!=4)errors=errors+1;
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_dsd);
  end
endmodule
