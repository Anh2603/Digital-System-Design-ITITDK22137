`timescale 1ns/1ps
module tb_lab1_demo;
  reg clk=0; always #10 clk=~clk;
  reg [15:0] sw=0; wire [17:0] led; wire [8:0] ledg; wire tx;
  de2_top_core #(.LAB(1)) dut(clk,1'b1,sw,led,ledg,tx);
  integer errors=0;
  task check(input [3:0] a,b,op,input [7:0] y,input z);
  begin
    sw={4'b0,op,b,a}; #1;
    $display("a=%h b=%h op=%h -> LEDR[7:0]=%h Zero=%b",a,b,op,led[7:0],led[15]);
    if ({led[15],led[7:0]} !== {z,y}) errors=errors+1;
  end
  endtask
  initial begin
    $dumpfile("sim/tb_lab1_demo.vcd"); $dumpvars(0,tb_lab1_demo);
    check(3,2,0,5,0); check(3,3,8,0,1); check(2,13,8,5,0); check(8,1,2,1,0);
    check(8,1,3,0,1); check(12,1,13,254,0); check(12,1,5,254,0); check(6,3,7,2,0);
    if(errors==0) $display("PASS tb_lab1_demo"); else $fatal(1,"FAIL tb_lab1_demo: %0d",errors);
    $finish;
  end
endmodule
