`timescale 1ns/1ps
module tb_top;
  import alu_pkg::*;
  logic clk=0;
  always #5 clk=~clk;
  alu_if vif(clk);
  alu dut (.clk(clk),.rst_n(vif.rst_n),.valid_in(vif.valid_in),
           .a(vif.a),.b(vif.b),.op(vif.op),
           .valid_out(vif.valid_out),.result(vif.result));
  environment env;
  int n=300;
  initial begin
    if($value$plusargs("NUM=%d",n)) $display("+NUM=%0d",n);
    $display("E11 ALU LAYERED TESTBENCH: num=%0d",n);
    env=new(vif);
    env.run(n);
    $finish;
  end
endmodule
