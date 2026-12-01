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

  reg  g = 1, d = 0, clr = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0;

  latch_clr_gate     u_gate (.g(g), .d(d), .clr(clr), .q(q_gate));
  latch_clr_dataflow u_df   (.g(g), .d(d), .clr(clr), .q(q_df));
  latch_clr_behav    u_bh   (.g(g), .d(d), .clr(clr), .q(q_bh));

  task step(input c, input gv, input dv);
    begin
      clr = c; g = gv; d = dv; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | clr=%b g=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
               clr, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 5 | D Latch with Positive Gate and Asynchronous Clear");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    step(0,1,1); step(0,0,0);          // load 1, then hold 1
    step(1,0,0);                       // clear while opaque
    step(0,0,1);                       // still 0 (hold)
    step(0,1,1);                       // transparent -> 1
    step(1,1,1);                       // clear beats g = 1, d = 1
    step(0,1,1);                       // released -> follows d again
    step(0,0,0);
    $display("RESULT [%0s %0s] Example 5: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
