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

  reg clk = 0, si = 0;
  reg [15:0] pattern = 16'b1100_1010_0011_0101;  // bytes CA, 35
  integer k;
  wire [7:0] po_gate, po_df, po_bh;
  integer err = 0;
  reg     ok;

  sh_sipo_gate     u_gate (.clk(clk), .si(si), .po(po_gate));
  sh_sipo_dataflow u_df   (.clk(clk), .si(si), .po(po_df));
  sh_sipo_behav    u_bh   (.clk(clk), .si(si), .po(po_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (po_gate ^ 0) === (po_bh ^ 0) && (po_df ^ 0) === (po_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s si=%b | tmp=%b | po: gate=%h df=%h bh=%h | %s", $time, why, si,
               u_bh.tmp, po_gate, po_df, po_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 22 | 8-bit Shift-Left Register, Positive-Edge Clock, Serial In and Parallel Out (SIPO)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 16; k = k + 1) begin   // serial pattern 1100_1010_0011_0101
      @(negedge clk) si = pattern[15-k];
    end
    repeat (1) @(negedge clk);
    $display("RESULT [%0s %0s] Example 22: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
