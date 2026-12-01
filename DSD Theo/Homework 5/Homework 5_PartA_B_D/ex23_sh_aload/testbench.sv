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

  reg clk = 0, si = 0, load = 0;
  reg [7:0] d = 8'h00;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_aload_gate     u_gate (.clk(clk), .load(load), .si(si), .d(d), .so(so_gate));
  sh_aload_dataflow u_df   (.clk(clk), .load(load), .si(si), .d(d), .so(so_df));
  sh_aload_behav    u_bh   (.clk(clk), .load(load), .si(si), .d(d), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s load=%b d=%h | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, load, d,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 23 | 8-bit Shift-Left Register, Positive-Edge Clock, Asynchronous Parallel Load, Serial In and Serial Out (PISO)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #2 d = 8'hB4; load = 1; #4 check("load ");  // load 1011_0100
    #1 load = 0;
    repeat (8) @(negedge clk);              // shift out MSB first
    #3 d = 8'h5A; load = 1; #4 check("load ");  // second byte 0101_1010
    #1 load = 0;
    repeat (8) @(negedge clk);
    $display("RESULT [%0s %0s] Example 23: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
