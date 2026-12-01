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

  reg        clk = 0, en = 1;
  reg  [4:0] addr = 0;
  wire [3:0] d_gate, d_df, d_bh;
  integer    k, err = 0;

  rom_ro_gate     u_gate (.clk(clk), .en(en), .addr(addr), .data(d_gate));
  rom_ro_dataflow u_df   (.clk(clk), .en(en), .addr(addr), .data(d_df));
  rom_ro_behav    u_bh   (.clk(clk), .en(en), .addr(addr), .data(d_bh));

  always #10 clk = ~clk;

  reg [4:0] addr_prev = 0;  reg en_prev = 1;       // address seen at the last edge
  always @(posedge clk) begin addr_prev <= addr; en_prev <= en; end

  always @(posedge clk) begin
    #8;
    if (addr_prev < 16 && (d_gate !== d_bh || d_df !== d_bh)) err = err + 1;
    $display("%t | en=%b addr(sampled)=%2d | data gate=%b df=%b bh=%b | %s", $time, en_prev,
             addr_prev, d_gate, d_df, d_bh, (addr_prev >= 16) ? "don't care" :
             (d_gate === d_bh && d_df === d_bh) ? "OK" : "MISMATCH");
  end
  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 57 | ROM with Registered Output");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 16; k = k + 1) @(negedge clk) addr = k;   // all 16 words
    @(negedge clk) begin addr = 5'd3; en = 0; end            // en = 0: hold
    @(negedge clk) begin addr = 5'd20; en = 1; end           // addr >= 16
    @(negedge clk) addr = 5'd6;
    @(negedge clk);
    $display("RESULT [%0s %0s] Example 57: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
