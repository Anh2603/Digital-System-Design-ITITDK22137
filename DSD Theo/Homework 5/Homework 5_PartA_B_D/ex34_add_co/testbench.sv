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
  wire [7:0] s_gate, s_df, s_bh;
  wire       c_gate, c_df, c_bh;
  reg  [8:0] expected;
  integer k, err = 0;

  add_co_gate     u_gate (.a(a), .b(b), .sum(s_gate), .co(c_gate));
  add_co_dataflow u_df   (.a(a), .b(b), .sum(s_df),   .co(c_df));
  add_co_behav    u_bh   (.a(a), .b(b), .sum(s_bh),   .co(c_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d | co,sum: gate=%b,%3d df=%b,%3d bh=%b,%3d %s",
             $time, a, b, c_gate, s_gate, c_df, s_df, c_bh, s_bh, note);
  endtask

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 34 | Unsigned 8-bit Adder with Carry Out");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b} = $random(seed);
      #1;
      expected = a + b;
      if ({c_gate, s_gate} !== expected ||
          {c_df, s_df} !== expected ||
          {c_bh, s_bh} !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b | results (co, sum)");
    a = 100; b = 50;           #10 show("");
    a = 200; b = 100;          #10 show("");
    a = 255; b = 1;            #10 show("");
    a = 128; b = 128;          #10 show("");
    $display("RESULT [%0s %0s] Example 34: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
