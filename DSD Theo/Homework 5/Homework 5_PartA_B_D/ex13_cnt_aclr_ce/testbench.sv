// ======================= STUDENT IDENTIFICATION =======================
`define STUDENT_NAME "Nguyen Trung Anh"
`define STUDENT_ID   "ITITDK22137"
`define ID_NUM       22137  // numeric portion of the student ID
`define ID_SEED      37     // final two numeric digits of the student ID
// ======================================================================
`timescale 1ns/1ps
module tb;
  integer seed = `ID_SEED;
  integer student_id = `ID_NUM;
  reg [8*16:1] student_name = `STUDENT_NAME;

  reg clk = 0, clr = 1, ce = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  cnt_aclr_ce_gate     u_gate (.clk(clk), .clr(clr), .ce(ce), .q(q_gate));
  cnt_aclr_ce_dataflow u_df   (.clk(clk), .clr(clr), .ce(ce), .q(q_df));
  cnt_aclr_ce_behav    u_bh   (.clk(clk), .clr(clr), .ce(ce), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s clr=%b ce=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, clr, ce,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 13 | 4-bit Unsigned Up Counter with Asynchronous Clear and Clock Enable");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #15 clr = 0;
    repeat (4) @(negedge clk);
    ce = 0; repeat (3) @(negedge clk);    // hold
    ce = 1; repeat (3) @(negedge clk);
    #4 clr = 1; #5 check("async");
    #4 clr = 0;
    repeat (3) @(negedge clk);
    $display("RESULT [%0s %0s] Example 13: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
