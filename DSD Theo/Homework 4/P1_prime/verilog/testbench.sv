`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B1 testbench: all 16 inputs, expected p by trial division
module tb;
  reg  [3:0] n;
  wire p_str, p_df, p_beh;
  reg  e;
  integer i, d, errors = 0;

  prime4_str u1 (n, p_str);
  prime4_df  u2 (n, p_df);
  prime4_beh u3 (n, p_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" n  n3n2n1n0 | str df beh | exp");
    for (i = 0; i < 16; i = i + 1) begin
      n = i[3:0];
      #10;
      // trial division: prime if >= 2 and no divisor d in 2..i-1
      e = (i >= 2);
      for (d = 2; d < i; d = d + 1)
        if (i % d == 0) e = 1'b0;
      if (p_str === e && p_df === e && p_beh === e)
        $display("%2d   %b    |  %b   %b   %b  |  %b  PASS", i, n, p_str, p_df, p_beh, e);
      else begin
        $display("%2d   %b    |  %b   %b   %b  |  %b  FAIL", i, n, p_str, p_df, p_beh, e);
        errors = errors + 1;
      end
    end
    $display("checked 16 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
