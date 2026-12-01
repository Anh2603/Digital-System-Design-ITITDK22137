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

  reg        clk = 0, reset = 1, x1 = 0;
  wire       o_gate, o_df, o_bh;
  integer    k, err = 0;
  reg [15:0] xseq = 16'b1010_0110_1100_1011;   // x1 values, MSB first

  fsm1_gate     u_gate (.clk(clk), .reset(reset), .x1(x1), .outp(o_gate));
  fsm1_dataflow u_df   (.clk(clk), .reset(reset), .x1(x1), .outp(o_df));
  fsm1_behav    u_bh   (.clk(clk), .reset(reset), .x1(x1), .outp(o_bh));

  always #10 clk = ~clk;

  function [8*2:1] sname(input [1:0] st);
    sname = (st == 2'b00) ? "s1" : (st == 2'b01) ? "s2" : (st == 2'b10) ? "s3" :
            (st == 2'b11) ? "s4" : "??";
  endfunction

  always @(posedge clk) begin
    #8;
    if (o_gate !== o_bh || o_df !== o_bh || u_gate.state !== u_bh.state) err = err + 1;
    $display("%t | reset=%b x1=%b | state=%s | outp gate=%b df=%b bh=%b | %s", $time,
             reset, x1, sname(u_bh.state), o_gate, o_df, o_bh,
             (o_gate === o_bh && o_df === o_bh && u_gate.state === u_bh.state) ? "OK" : "MISMATCH");
  end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 59 | FSM with a Single Process (registered output)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #15 reset = 0;
    for (k = 0; k < 16; k = k + 1)
      @(negedge clk) x1 = xseq[15-k];
    #3 reset = 1; #5 reset = 0;                 // asynchronous reset mid-cycle
    repeat (3) @(negedge clk);
    $display("RESULT [%0s %0s] Example 59: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
