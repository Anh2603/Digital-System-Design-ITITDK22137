`timescale 1ns/1ps
// Reusable checker: attached to fifo using bind in tb.sv.
module fifo_sva #(parameter int DEPTH=4)
  (input logic clk,rst_n,wr_en,rd_en,full,empty,
   input logic [$clog2(DEPTH+2)-1:0] count);
  int n_full=0,n_fill=0,n_wr_full=0,n_rd_empty=0,n_simul=0;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  default clocking @(posedge clk); endclocking
  default disable iff (!rst_n);

  A_COUNT_MAX: assert property (count<=DEPTH)
    else $display("cycle %2d: A_COUNT_MAX count=%0d > DEPTH=%0d",cyc(),count,DEPTH);
  A_FULL: assert property (full==(count==DEPTH))
    else $display("cycle %2d: A_FULL flag wrong count=%0d full=%b",cyc(),count,full);
  A_EMPTY: assert property (empty==(count==0))
    else $display("cycle %2d: A_EMPTY FAIL",cyc());
  A_NOT_BOTH: assert property (!(full && empty))
    else $display("cycle %2d: A_NOT_BOTH FAIL",cyc());
  A_INC: assert property (wr_en && !full && !rd_en |=> count==$past(count)+1)
    else $display("cycle %2d: A_INC FAIL",cyc());
  A_DEC: assert property (rd_en && !empty && !wr_en |=> count==$past(count)-1)
    else $display("cycle %2d: A_DEC FAIL count=%0d",cyc(),count);
  A_HOLD_FULL: assert property (full && wr_en && !rd_en |=> full)
    else $display("cycle %2d: A_HOLD_FULL FAIL",cyc());
  A_NO_X: assert property (!$isunknown({full,empty,count}))
    else $display("cycle %2d: A_NO_X FAIL",cyc());
  C_FULL: cover property ($rose(full)) n_full++;
  C_FILL: cover property (empty ##1 (!empty)[*3] ##1 full) n_fill++;
  C_WR_FULL: cover property (full && wr_en) n_wr_full++;
  C_RD_EMPTY: cover property (empty && rd_en) n_rd_empty++;
  C_SIMUL: cover property (wr_en && rd_en && !full && !empty) n_simul++;
  final $display("COVER: full reached %0d, fast fill %0d, wr_full %0d, rd_empty %0d, simultaneous %0d",
                 n_full,n_fill,n_wr_full,n_rd_empty,n_simul);
endmodule
