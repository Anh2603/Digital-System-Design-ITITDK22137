`timescale 1ns/1ps
module tb;
`ifdef W3
  localparam int W=3;
`else
  localparam int W=4;
`endif
  logic clk=0, rst_n=0, en=0, up=1;
  logic [W-1:0] count;
  logic at_max;
  int errs=0;
  logic [W-1:0] ref_count='0;
  counter #(.W(W)) dut (.*);
  always #5 clk=~clk;
  function automatic logic [W-1:0] model(input logic [W-1:0] old_count,
                                          input logic e, input logic u);
    if (!e) return old_count;
    return u ? old_count+1'b1 : old_count-1'b1;
  endfunction
  task automatic step(input logic e, u, ref int err_counter);
    @(negedge clk); en=e; up=u;
    ref_count=model(ref_count,e,u);
    @(posedge clk); #1;
    if (count !== ref_count) begin
      $display("MISMATCH t=%0t: count=%0d expected=%0d",$time,count,ref_count);
      err_counter++;
    end
  endtask
  function automatic void show(input string msg="state");
    $display("t=%0t %-14s count=%0d at_max=%0b",$time,msg,count,at_max);
  endfunction
  initial begin
    $timeformat(-9,0," ns",0);
    $display("E03 COUNTER W=%0d",W);
    #2; rst_n=0;
    repeat(2) @(negedge clk);
    rst_n=1;
    @(posedge clk); #1; show("reset");
    repeat(4) step(1,1,errs);
    show("4 x up");
    repeat(12) step(1,1,errs);
    show("16 x up");
    repeat(2) step(1,0,errs);
    show("2 x down");
    step(0,0,errs); show("hold");
    $display("E03 SUMMARY: errors=%0d %s",errs,errs?"FAIL":"PASS");
    $finish;
  end
endmodule
