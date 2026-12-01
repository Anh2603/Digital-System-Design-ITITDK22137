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

  reg clk = 0, si = 0, clr = 1;
  reg [15:0] pattern = 16'b1111_1111_1010_0000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_aclr_gate     u_gate (.clk(clk), .clr(clr), .si(si), .so(so_gate));
  sh_aclr_dataflow u_df   (.clk(clk), .clr(clr), .si(si), .so(so_df));
  sh_aclr_behav    u_bh   (.clk(clk), .clr(clr), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s clr=%b si=%b | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, clr, si,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 20 | 8-bit Shift-Left Register, Positive-Edge Clock, Asynchronous Clear, Serial In and Serial Out");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    #15 clr = 0;
    for (k = 0; k < 12; k = k + 1) begin
      @(negedge clk) si = pattern[15-k];
    end
    #4 clr = 1; #5 check("async");          // clear in the middle of the stream
    #2 clr = 0;
    repeat (4) @(negedge clk);
    $display("RESULT [%0s %0s] Example 20: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
