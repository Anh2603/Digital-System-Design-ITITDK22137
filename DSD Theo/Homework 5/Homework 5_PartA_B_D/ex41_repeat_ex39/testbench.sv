// Example 41: repeated template of Example 39; original module names retained.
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

  reg         clk = 0;
  reg  [17:0] a = 0, b = 0;
  wire [35:0] m_gate, m_df, m_bh;
  reg  [35:0] expq [0:15];              // expected-result queue
  integer     cyc = 0, err = 0, checked = 0;

  mult_p1_gate     u_gate (.clk(clk), .a(a), .b(b), .mult(m_gate));
  mult_p1_dataflow u_df   (.clk(clk), .a(a), .b(b), .mult(m_df));
  mult_p1_behav    u_bh   (.clk(clk), .a(a), .b(b), .mult(m_bh));

  always #10 clk = ~clk;

  always @(posedge clk) begin
    expq[cyc % 16] <= a * b;           // value that must appear 5 cycles later
    cyc <= cyc + 1;
    #8;
    if (cyc > 5) begin
      checked = checked + 1;
      if (m_gate !== expq[(cyc - 5) % 16] || m_df !== m_bh || m_gate !== m_bh)
        err = err + 1;
    end
    if (cyc <= 14)
      $display("%t | cyc %2d | a=%5d b=%5d | mult gate=%11d df=%11d bh=%11d", $time,
               cyc, a, b, m_gate, m_df, m_bh);
  end

  initial begin
    $display("==============================================================");
    $display(" DSD HW5 | Example 41 | Pipelined 18x18 Multiplier - Multiplication Outside the always Block, Pipeline Stages as Single Registers (repeated template of Example 39)");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");

    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    @(negedge clk) begin a = 3;      b = 5;      end
    @(negedge clk) begin a = 100;    b = 200;    end
    @(negedge clk) begin a = 1000;   b = 1000;   end
    @(negedge clk) begin a = 262143; b = 262143; end   // max 18-bit
    @(negedge clk) begin a = 12345;  b = 6789;   end
    @(negedge clk) begin a = 0;      b = 77;     end
    repeat (40) @(negedge clk) begin a = $random(seed); b = $random(seed); end
    repeat (6) @(negedge clk);
    $display("Checked %0d pipelined results (latency 5 clocks): %0d errors", checked, err);
    $display("RESULT [%0s %0s] Example 41: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
