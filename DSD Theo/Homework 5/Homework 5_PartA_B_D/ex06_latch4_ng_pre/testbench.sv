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

  reg        g = 0, pre = 0;
  reg  [3:0] d = 4'h0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  latch4_ng_pre_gate     u_gate (.g(g), .d(d), .pre(pre), .q(q_gate));
  latch4_ng_pre_dataflow u_df   (.g(g), .d(d), .pre(pre), .q(q_df));
  latch4_ng_pre_behav    u_bh   (.g(g), .d(d), .pre(pre), .q(q_bh));

  task step(input p, input gv, input [3:0] dv);
    begin
      pre = p; g = gv; d = dv; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | pre=%b g=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s", $time,
               pre, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 6 | 4-bit Latch with Inverted Gate and Asynchronous Preset");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    step(0,0,4'h3); step(0,0,4'h6);    // transparent (g = 0)
    step(0,1,4'h9); step(0,1,4'hA);    // hold 6
    step(1,1,4'hA);                    // preset -> F
    step(0,1,4'h2);                    // hold F
    step(0,0,4'h2); step(0,0,4'h8);    // transparent again
    $display("RESULT [%0s %0s] Example 6: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
