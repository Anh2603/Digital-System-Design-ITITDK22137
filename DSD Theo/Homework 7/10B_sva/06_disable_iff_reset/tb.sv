`timescale 1ns/1ps
module counter(input logic clk,rst,en,output logic [3:0] q);
  always_ff @(posedge clk or posedge rst)
    if (rst) q<=0;
    else if (en) q<=q+1'b1;
endmodule
module tb;
  logic clk=0,rst=1,en=0;
  logic [3:0] q;
  int no_rst_errors=0, rst_errors=0, after_hits=0;
  counter dut(.*);
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction

  P_NO_RST: assert property (@(posedge clk) en |=> q==4'($past(q)+1))
    else begin no_rst_errors++; $display("cycle %2d: P_NO_RST FAIL q=%0d past_q=%0d",
                                       cyc(),q,$past(q)); end
  P_RST: assert property (@(posedge clk) disable iff (rst) en |=> q==4'($past(q)+1))
    else begin rst_errors++; $display("cycle %2d: P_RST FAIL",cyc()); end
  P_AFTER: assert property (@(posedge clk) $fell(rst) |-> q==0)
    else $display("cycle %2d: P_AFTER FAIL",cyc());
  C_AFTER: cover property (@(posedge clk) $fell(rst) ##0 q==0)
    begin after_hits++; $display("cycle %2d: reset released, q = 0 (cover)",cyc()); end

  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    repeat(2) @(negedge clk); rst=0; en=1;  // release at cycle 3
    repeat(6) @(negedge clk); rst=1;      // assert at cycle 9, en still high
    @(negedge clk); rst=0;                // release at cycle 10
    repeat(5) @(negedge clk);
    $display("SUMMARY: P_NO_RST fail=%0d P_RST fail=%0d reset_cover=%0d",
             no_rst_errors,rst_errors,after_hits);
    $finish;
  end
endmodule
