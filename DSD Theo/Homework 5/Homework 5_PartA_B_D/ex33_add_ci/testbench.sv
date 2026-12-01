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

  reg  [7:0] a, b;
  reg        ci;
  wire [7:0] s_gate, s_df, s_bh;
  reg  [7:0] expected;
  integer k, err = 0;

  add_ci_gate     u_gate (.a(a), .b(b), .ci(ci), .sum(s_gate));
  add_ci_dataflow u_df   (.a(a), .b(b), .ci(ci), .sum(s_df));
  add_ci_behav    u_bh   (.a(a), .b(b), .ci(ci), .sum(s_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d + %b | %3d %3d %3d %s",
             $time, a, b, ci, s_gate, s_df, s_bh, note);
  endtask

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 33 | Unsigned 8-bit Adder with Carry In");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, ci} = $random(seed);
      #1;
      expected = a + b + ci;
      if (s_gate !== expected || s_df !== expected || s_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b + ci | gate df  bh");
    a = 25;  b = 17; ci = 0;   #10 show("");
    ci = 1;                    #10 show("");
    a = 200; b = 100; ci = 0;  #10 show("(300 mod 256)");
    a = 255; b = 0;  ci = 1;   #10 show("(carry lost)");
    a = 127; b = 128; ci = 0;  #10 show("");
    $display("RESULT [%0s %0s] Example 33: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
