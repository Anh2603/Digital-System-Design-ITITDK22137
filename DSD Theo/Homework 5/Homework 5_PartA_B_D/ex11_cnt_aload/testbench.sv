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

  reg clk = 0, load = 0;
  reg [3:0] d = 4'd0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  cnt_aload_gate     u_gate (.clk(clk), .load(load), .d(d), .q(q_gate));
  cnt_aload_dataflow u_df   (.clk(clk), .load(load), .d(d), .q(q_df));
  cnt_aload_behav    u_bh   (.clk(clk), .load(load), .d(d), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s load=%b d=%2d | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, load, d,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 11 | 4-bit Unsigned Up Counter with Asynchronous Load from Primary Input");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #2 d = 4'd3; load = 1; #4 check("load ");   // load 3 before any clock edge
    #1 load = 0;                                // release 3 ns before the edge
    repeat (4) @(negedge clk);
    #3 d = 4'd13; load = 1; #4 check("load "); // async load mid-cycle
    #1 load = 0;                                // released well before the edge
    repeat (5) @(negedge clk);
    $display("RESULT [%0s %0s] Example 11: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
