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

  reg  t = 1, i = 1;
  wire o_gate, o_df, o_bh;
  integer err = 0, k;

  three_st_gate     u_gate (.t(t), .i(i), .o(o_gate));
  three_st_dataflow u_df   (.t(t), .i(i), .o(o_df));
  three_st_behav    u_bh   (.t(t), .i(i), .o(o_bh));

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 7 | Tri-State Element Using a Combinational Process (always block)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  time | t i | o_gate o_df o_bh | check");
    for (k = 0; k < 4; k = k + 1) begin          // exhaustive truth table
      {t, i} = k; #10;
      if (o_gate !== o_bh || o_df !== o_bh) err = err + 1;
      $display("%t | %b %b |   %b      %b    %b   | %s", $time, t, i,
               o_gate, o_df, o_bh,
               (o_gate === o_bh && o_df === o_bh) ? "OK" : "MISMATCH");
    end
    t = 0; i = 1; #10; i = 0; #10; t = 1; #10;    // extra activity for the wave
    $display("RESULT [%0s %0s] Example 7: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
