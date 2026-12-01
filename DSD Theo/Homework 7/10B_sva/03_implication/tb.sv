`timescale 1ns/1ps
module tb;
  logic clk=0,a=0,b=0;
  bit [5:0] A=6'b011010, B=6'b010110; // cycles 2..7, bit 5 first
  int over_fail=0,next_fail=0,over_hit=0,next_hit=0;
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  P_OVERLAP: assert property (@(posedge clk) a |-> b)
    else begin over_fail++; $display("cycle %2d: a |-> b FAIL",cyc()); end
  P_NEXT: assert property (@(posedge clk) a |=> b)
    else begin next_fail++; $display("cycle %2d: a |=> b FAIL",cyc()); end
  C_OVERLAP: cover property (@(posedge clk) a ##0 b)
    begin over_hit++; $display("cycle %2d: a |-> b real pass",cyc()); end
  C_NEXT: cover property (@(posedge clk) a ##1 b)
    begin next_hit++; $display("cycle %2d: a |=> b real pass",cyc()); end
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    for (int i=5;i>=0;i--) begin
      @(negedge clk); a=A[i]; b=B[i];
    end
    @(negedge clk); a=0; b=0;
    repeat(3) @(negedge clk);
    $display("SUMMARY: over_fail=%0d next_fail=%0d over_cover=%0d next_cover=%0d",
             over_fail,next_fail,over_hit,next_hit);
    $finish;
  end
endmodule
