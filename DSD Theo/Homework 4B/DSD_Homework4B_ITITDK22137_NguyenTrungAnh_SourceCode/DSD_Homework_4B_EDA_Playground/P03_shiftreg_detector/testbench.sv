// DSD Homework 4B - P03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_det_sr;
 reg clk=0,reset=1,din=0;reg [3:0] pattern=4'b0110;
 wire zr,zf;integer i,errors=0,c1001=0,c1111=0,phase;
 det_sr #(.N(4))dut(clk,reset,din,pattern,zr);
 det0110_mealy fixed(clk,reset,din,zf);
 always #5 clk=~clk;
 reg [2:0] hist=0;reg expect_r;
 initial begin
  @(negedge clk);reset=0;
  for(phase=0;phase<3;phase=phase+1)begin
   // Reset histories, then exercise each programmable pattern.
   reset=1;@(posedge clk);#1;@(negedge clk);reset=0;
   hist=0;
   case(phase)
    0:pattern=4'b0110;
    1:pattern=4'b1001;
    2:pattern=4'b1111;
   endcase
   for(i=0;i<3000;i=i+1)begin
    din=$random&1;
    expect_r=(i>=3)&&({hist,din}==pattern);
    #1;
    if(zr!==expect_r)errors=errors+1;
    if(phase==0 && zf!==expect_r)errors=errors+1;
    if(phase==1 && zr)c1001=c1001+1;
    if(phase==2 && zr)c1111=c1111+1;
    @(posedge clk);#1;
    hist={hist[1:0],din};
    @(negedge clk);
   end
  end
  $display("Observed DUT matches: 1001=%0d 1111=%0d",c1001,c1111);
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_det_sr);
  end
endmodule
