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

  reg clk = 0, si = 0, sload = 1;
  reg [7:0] d = 8'hB4;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_sload_gate     u_gate (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_gate));
  sh_sload_dataflow u_df   (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_df));
  sh_sload_behav    u_bh   (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s sload=%b d=%h | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, sload, d,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 24 | 8-bit Shift-Left Register, Positive-Edge Clock, Synchronous Parallel Load, Serial In and Serial Out");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    @(negedge clk) sload = 0;               // B4 loaded at first edge
    repeat (7) @(negedge clk);
    d = 8'h5A; sload = 1;                   // load next byte synchronously
    @(negedge clk) sload = 0;
    repeat (8) @(negedge clk);
    $display("RESULT [%0s %0s] Example 24: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
