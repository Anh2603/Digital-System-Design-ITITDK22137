`timescale 1ns/1ps
module tb;
  logic clk=0,start=0,a=0,b=0,done=0;
  int fixed_fail=0,range_fail=0,consec_fail=0;
  int fixed_hit=0,range_hit=0,consec_hit=0;
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  FIXED: assert property (@(posedge clk) start |-> ##2 done)
    else begin fixed_fail++; $display("cycle %2d: FIXED FAIL",cyc()); end
  RANGE: assert property (@(posedge clk) start |-> ##[1:3] done)
    else begin range_fail++; $display("cycle %2d: RANGE FAIL",cyc()); end
  CONSEC: assert property (@(posedge clk) $rose(a) |-> a[*3] ##1 done)
    else begin consec_fail++; $display("cycle %2d: CONSEC FAIL",cyc()); end
  C_FIXED: cover property (@(posedge clk) start ##2 done)
    begin fixed_hit++; $display("cycle %2d: FIXED cover",cyc()); end
  C_RANGE: cover property (@(posedge clk) first_match(start ##[1:3] done))
    begin range_hit++; $display("cycle %2d: RANGE cover",cyc()); end
  C_CONSEC: cover property (@(posedge clk) $rose(a) ##0 a[*3] ##1 done)
    begin consec_hit++; $display("cycle %2d: CONSEC cover",cyc()); end
  task automatic tick(logic s,logic aa,logic bb,logic dd);
    @(negedge clk); start=s; a=aa; b=bb; done=dd;
  endtask
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    // Attempt 1 starts cycle 2; done appears cycles 4 and 6.
    tick(1,0,0,0); tick(0,1,0,0); tick(0,1,0,1);
    tick(0,1,0,0); tick(0,0,0,1);
    tick(0,0,0,0); tick(0,0,0,0); // cycles 7 and 8 idle
    // Attempt 2 starts cycle 9; a lasts only 2 clocks.
    tick(1,0,0,0); tick(0,1,0,0); tick(0,1,0,0);
    tick(0,0,0,0); tick(0,0,0,0);
    repeat(3) @(negedge clk);
    $display("SUMMARY: FIXED pass=%0d fail=%0d RANGE pass=%0d fail=%0d CONSEC pass=%0d fail=%0d",
             fixed_hit,fixed_fail,range_hit,range_fail,consec_hit,consec_fail);
    $finish;
  end
endmodule
