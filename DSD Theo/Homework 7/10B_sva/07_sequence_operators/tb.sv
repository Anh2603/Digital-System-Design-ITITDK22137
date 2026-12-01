`timescale 1ns/1ps
module tb;
  logic clk=0,a=0,b=0,c=0,d=0,en=0;
  int n_and=0,n_or=0,n_inter=0,n_thr=0,n_first=0;
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  sequence s1; a ##1 b; endsequence
  sequence s2; a ##2 c; endsequence
  C_AND: cover property (@(posedge clk) s1 and s2)
    begin n_and++; $display("cycle %2d: AND match",cyc()); end
  C_OR: cover property (@(posedge clk) s1 or s2)
    begin n_or++; $display("cycle %2d: OR match",cyc()); end
  C_INTER: cover property (@(posedge clk) (a ##[1:3] d) intersect (a ##2 c))
    begin n_inter++; $display("cycle %2d: INTERSECT match",cyc()); end
  C_THR: cover property (@(posedge clk) en throughout (a ##1 b ##1 c))
    begin n_thr++; $display("cycle %2d: THROUGHOUT match",cyc()); end
  C_FIRST: cover property (@(posedge clk) first_match(a ##[1:4] c))
    begin n_first++; $display("cycle %2d: FIRST_MATCH match",cyc()); end

  task automatic t(logic aa,logic bb,logic cc,logic dd,logic ee);
    @(negedge clk); a=aa; b=bb; c=cc; d=dd; en=ee;
  endtask
  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    // Cycle: 2 3 4 5 6 7 8 9
    // a    : 1 0 0 0 0 0 0 0
    // b    : 0 1 0 0 0 0 0 0
    // c    : 0 0 1 0 1 0 0 0
    // d    : 0 0 1 0 0 0 0 0
    // en   : 1 1 1 1 0 0 0 0
    t(1,0,0,0,1); t(0,1,0,0,1); t(0,0,1,1,1); t(0,0,0,0,1);
    t(0,0,1,0,0); t(0,0,0,0,0); t(0,0,0,0,0); t(0,0,0,0,0);
    repeat(3) @(negedge clk);
    $display("matches: and=%0d or=%0d intersect=%0d throughout=%0d first_match=%0d",
             n_and,n_or,n_inter,n_thr,n_first);
    $finish;
  end
endmodule
