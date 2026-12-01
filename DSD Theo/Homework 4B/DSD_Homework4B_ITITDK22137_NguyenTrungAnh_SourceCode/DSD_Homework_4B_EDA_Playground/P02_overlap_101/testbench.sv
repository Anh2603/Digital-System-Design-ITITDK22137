// DSD Homework 4B - P02
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
`timescale 1ns/1ps
module tb_count101;
 reg clk=0,reset=1,din=0;wire zo,zn;wire [7:0] co,cn;
 count101 dut(clk,reset,din,zo,zn,co,cn);
 always #5 clk=~clk;
 reg [15:0] bits=16'b1010101101011010;
 integer i,eo=0,en=0,errors=0,non_last=-3;
 reg [2:0] w=0;reg ro,rn;
 initial begin
  @(negedge clk);reset=0;
  for(i=15;i>=0;i=i-1)begin
   din=bits[i];w={w[1:0],din};
   ro=(i<=13)&&(w==3'b101);
   rn=ro && ((15-i)-non_last>=3);
   #1;if(zo!==ro || zn!==rn)errors=errors+1;
   if(ro)eo=eo+1;
   if(rn)begin en=en+1;non_last=15-i;end
   @(posedge clk);#1;
   if(co!==eo || cn!==en)errors=errors+1;
   @(negedge clk);
  end
  $display("overlap=%0d nonoverlap=%0d",eo,en);
  if(errors==0)$display("*** PASS ***");else $display("*** FAIL *** %0d",errors);
  $finish;
 end

  // EDA Playground waveform export (EPWave).
  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_count101);
  end
endmodule
