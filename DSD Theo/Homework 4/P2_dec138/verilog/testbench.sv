`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B2 testbench: all 64 combinations of (g1, g2a_n, g2b_n, a); expected built bit by bit
module tb;
  reg  [2:0] a;
  reg        g1, g2a_n, g2b_n;
  wire [7:0] y_str, y_df, y_beh;
  reg  [7:0] e;
  integer i, k, errors = 0;

  dec138_str u1 (a, g1, g2a_n, g2b_n, y_str);
  dec138_df  u2 (a, g1, g2a_n, g2b_n, y_df);
  dec138_beh u3 (a, g1, g2a_n, g2b_n, y_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("g1 g2a_n g2b_n a   | y_n(str)  y_n(df)   y_n(beh)  expected");
    for (i = 0; i < 64; i = i + 1) begin
      {g1, g2a_n, g2b_n, a} = i[5:0];
      #10;
      for (k = 0; k < 8; k = k + 1)
        e[k] = ~( (g1 == 1'b1) && (g2a_n == 1'b0) && (g2b_n == 1'b0) && (a == k) );
      if (y_str === e && y_df === e && y_beh === e) begin
        if ((g1 && !g2a_n && !g2b_n) || a == 3'd0)    // all 8 enabled rows + one row per disabled group
          $display(" %b   %b     %b    %b | %b  %b  %b  %b  PASS", g1, g2a_n, g2b_n, a,
                   y_str, y_df, y_beh, e);
      end else begin
        $display(" %b   %b     %b    %b | %b  %b  %b  %b  FAIL", g1, g2a_n, g2b_n, a,
                 y_str, y_df, y_beh, e);
        errors = errors + 1;
      end
    end
    $display("checked 64 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
