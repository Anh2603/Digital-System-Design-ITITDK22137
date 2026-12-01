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

  reg  [2:0] sel;
  wire [7:0] res_gate, res_df, res_bh;
  integer    k, err = 0;

  dec8_dc_gate     u_gate (.sel(sel), .res(res_gate));
  dec8_dc_dataflow u_df   (.sel(sel), .res(res_df));
  dec8_dc_behav    u_bh   (.sel(sel), .res(res_bh));

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 30 | 1-of-8 Decoder with Unused Codes (don't-care inference)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  time | sel | res_gate res_df   res_bh   | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = k; #10;
      if (k < 6) begin
        if (res_gate !== res_bh || res_df !== res_bh) err = err + 1;
        $display("%t | %b | %b %b %b | %s", $time, sel, res_gate, res_df, res_bh,
                 (res_gate === res_bh && res_df === res_bh) ? "OK" : "MISMATCH");
      end else
        $display("%t | %b | %b %b %b | don't care (not compared)", $time, sel,
                 res_gate, res_df, res_bh);
    end
    $display("RESULT [%0s %0s] Example 30: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
