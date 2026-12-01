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

  rom_ra_gate     u_gate (.clk(clk), .en(en), .addr(addr), .data(d_gate));
  rom_ra_dataflow u_df   (.clk(clk), .en(en), .addr(addr), .data(d_df));
  rom_ra_behav    u_bh   (.clk(clk), .en(en), .addr(addr), .data(d_bh));

  always #10 clk = ~clk;

  always @(posedge clk) begin
    #8;
    if (u_bh.raddr < 16 && ((d_gate ^ 0) !== (d_bh ^ 0) || (d_df ^ 0) !== (d_bh ^ 0)))
      err = err + 1;
    $display("%t | en=%b raddr=%2d | data gate=%b df=%b bh=%b | %s", $time, en, u_bh.raddr,
             d_gate, d_df, d_bh, (u_bh.raddr >= 16) ? "don't care" :
             ((d_gate ^ 0) === (d_bh ^ 0) && (d_df ^ 0) === (d_bh ^ 0)) ? "OK" : "MISMATCH");
  end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 58 | ROM with Registered Address");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 16; k = k + 1) @(negedge clk) addr = k;
    @(negedge clk) begin addr = 5'd3; en = 0; end   // raddr frozen
    @(negedge clk) begin addr = 5'd20; en = 1; end  // >= 16: don't care
    @(negedge clk) addr = 5'd6;
    @(negedge clk);
    $display("RESULT [%0s %0s] Example 58: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
