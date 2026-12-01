`timescale 1ns/1ps
module tb;
  logic clk=0,rst_n=0,wr_en=0,rd_en=0;
  logic [7:0] wr_data=0,rd_data;
  logic full,empty;
  int score_errors=0,reads=0,writes=0;
  int first_score_cycle=-1;
  byte unsigned expected_q[$];
  byte unsigned expected_next=0;
  bit pending_rd=0;
  fifo #(.DEPTH(4),.DW(8)) dut(.*);
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction

  // Checker port count refers to DUT's internal signal, with NO RTL edits.
  bind fifo fifo_sva #(.DEPTH(DEPTH)) u_sva
    (.clk(clk),.rst_n(rst_n),.wr_en(wr_en),.rd_en(rd_en),
     .full(full),.empty(empty),.count(count));

  // Reference scoreboard compares registered rd_data one edge after a read.
  always @(posedge clk) begin
    if (!rst_n) begin expected_q.delete();pending_rd=0; end
    else begin
      if (pending_rd) begin
        if (rd_data !== expected_next) begin
          score_errors++;
          if (first_score_cycle<0) first_score_cycle=cyc();
          if (score_errors<=12)
            $display("cycle %2d: SCOREBOARD DATA ERROR got=%0d expected=%0d",cyc(),rd_data,expected_next);
        end
      end
      pending_rd=0;
      if (rd_en && !empty) begin
        reads++;
        if (expected_q.size()!=0) begin expected_next=expected_q.pop_front(); pending_rd=1; end
        else begin
          score_errors++;
          if (first_score_cycle<0) first_score_cycle=cyc();
          if (score_errors<=12) $display("cycle %2d: SCOREBOARD unexpected read",cyc());
        end
      end
      if (wr_en && !full) begin expected_q.push_back(wr_data); writes++; end
    end
  end

  initial begin
    $dumpfile("wave.vcd"); $dumpvars(0,tb);
    repeat(2) @(negedge clk); rst_n=1;
    for (int i=0;i<300;i++) begin
      @(negedge clk);
      wr_en=($urandom_range(0,99)<55);
      rd_en=($urandom_range(0,99)<45);
      wr_data=8'($urandom());
    end
    @(negedge clk);wr_en=0;rd_en=1; // drain
    repeat(15) @(negedge clk);
    rd_en=0;
    repeat(2) @(negedge clk);
    $display("SUMMARY: wr=%0d rd=%0d score_errors=%0d first_score_cycle=%0d left=%0d",
             writes,reads,score_errors,first_score_cycle,expected_q.size());
    $finish;
  end
endmodule
