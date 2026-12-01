`timescale 1ns/1ps
module tb;
  logic clk=0, req=0, gnt=0;
  int done_cnt=0, fail_cnt=0;
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction

  REQ_GNT: assert property (@(posedge clk) $rose(req) |-> ##[1:3] gnt)
    else begin fail_cnt++; $display("cycle %2d: REQ_GNT FAILED (grant not within 1..3)",cyc()); end
  C_REQ_GNT: cover property (@(posedge clk) $rose(req) ##[1:3] gnt)
    begin done_cnt++; $display("cycle %2d: handshake completed (cover)",cyc()); end
  NO_GNT_WITHOUT_REQ: assert property (@(posedge clk) gnt |-> req)
    else $display("cycle %2d: NO_GNT_WITHOUT_REQ FAILED",cyc());

  task automatic handshake(int wait_cycles);
    @(negedge clk) req=1;
    repeat(wait_cycles) @(negedge clk);
    gnt=1;
    @(negedge clk) begin req=0; gnt=0; end
    repeat(2) @(negedge clk);
  endtask
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    handshake(1);
    handshake(3);
    handshake(5); // request rises at cycle 14, fails at cycle 17.
    repeat(3) @(negedge clk);
    $display("SUMMARY: cover=%0d failures=%0d",done_cnt,fail_cnt);
    $finish;
  end
endmodule
