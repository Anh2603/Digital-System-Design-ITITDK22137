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

  reg  clk = 0, d = 0, s = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0;

  flop_ss_gate     u_gate (.clk(clk), .d(d), .s(s), .q(q_gate));
  flop_ss_dataflow u_df   (.clk(clk), .d(d), .s(s), .q(q_df));
  flop_ss_behav    u_bh   (.clk(clk), .d(d), .s(s), .q(q_bh));

  always #10 clk = ~clk;                        // 20 ns clock period

  always @(posedge clk) begin                   // sample 8 ns after each edge
    #8;
    if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
    $display("%t | s=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
             s, d, q_gate, q_df, q_bh,
             (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
  end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 1 | D Flip-Flop with Positive-Edge Clock and Synchronous Set");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  time | inputs  | gate / dataflow / behavioral | check");
    @(negedge clk) d = 1;
    @(negedge clk) d = 0;
    @(negedge clk) s = 1;                       // set wins over d = 0
    @(negedge clk) begin s = 0; d = 0; end
    @(negedge clk) d = 1;
    @(negedge clk) begin s = 1; d = 0; end
    @(negedge clk) s = 0;
    @(negedge clk);
    $display("RESULT [%0s %0s] Example 1: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
