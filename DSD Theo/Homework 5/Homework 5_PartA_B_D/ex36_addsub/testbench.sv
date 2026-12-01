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
  reg        oper;
  wire [7:0] r_gate, r_df, r_bh;
  reg  [7:0] expected;
  integer k, err = 0;

  addsub_gate     u_gate (.a(a), .b(b), .oper(oper), .res(r_gate));
  addsub_dataflow u_df   (.a(a), .b(b), .oper(oper), .res(r_df));
  addsub_behav    u_bh   (.a(a), .b(b), .oper(oper), .res(r_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d %s %3d | gate=%3d df=%3d bh=%3d %s",
             $time, a, oper ? "-" : "+", b, r_gate, r_df, r_bh, note);
  endtask

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 36 | Unsigned 8-bit Adder/Subtractor");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, oper} = $random(seed);
      #1;
      expected = oper ? a - b : a + b;
      if (r_gate !== expected || r_df !== expected || r_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time | operation | results");
    a = 100; b = 30; oper = 0; #10 show("");
    oper = 1;                  #10 show("");
    a = 10; b = 20;            #10 show("(= -10 mod 256)");
    oper = 0;                  #10 show("");
    $display("RESULT [%0s %0s] Example 36: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
