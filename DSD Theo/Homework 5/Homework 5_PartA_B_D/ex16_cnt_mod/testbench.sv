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

  reg  clk = 0, clr = 1;
  wire [3:0] q_gate, q_df, q_bh, q_bh16;
  integer err = 0;

  cnt_mod_gate                          u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_mod_dataflow #(.W(4), .MAX(10))   u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_mod_behav    #(.MAX_SQRT(4), .MAX(10)) u_bh (.clk(clk), .clr(clr), .q(q_bh));
  cnt_mod_behav                         u_def  (.clk(clk), .clr(clr), .q(q_bh16)); // MAX=16

  always #10 clk = ~clk;

  always @(posedge clk) begin
    #8;
    if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
    $display("%t | clr=%b | mod10: q_gate=%0d q_df=%0d q_bh=%0d | default(mod16)=%2d | %s",
             $time, clr, q_gate, q_df, q_bh, q_bh16,
             (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
  end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 16 | 4-bit Up Counter with Asynchronous Reset and Modulo Maximum (parameterised)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #15 clr = 0;
    repeat (22) @(negedge clk);
    $display("RESULT [%0s %0s] Example 16: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
