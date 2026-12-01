`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B4 testbench: all 10 x 10 x 2 = 200 valid inputs; expected values with % and / on integers
module tb;
  reg  [3:0] a, b;
  reg        cin;
  wire [3:0] s_str, s_df, s_beh;
  wire       c_str, c_df, c_beh;
  integer ia, ib, ic, sum, es, ec, errors = 0, count = 0;

  bcdadd_str u1 (a, b, cin, s_str, c_str);
  bcdadd_df  u2 (a, b, cin, s_df,  c_df);
  bcdadd_beh u3 (a, b, cin, s_beh, c_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("a b cin | cout s (str df beh) | expected");
    for (ia = 0; ia <= 9; ia = ia + 1)
      for (ib = 0; ib <= 9; ib = ib + 1)
        for (ic = 0; ic <= 1; ic = ic + 1) begin
          a = ia; b = ib; cin = ic;
          #10;
          sum = ia + ib + ic;
          es  = sum % 10;                 // expected BCD digit
          ec  = sum / 10;                 // expected decimal carry
          count = count + 1;
          if (s_str === es[3:0] && s_df === es[3:0] && s_beh === es[3:0] &&
              c_str === ec[0]   && c_df === ec[0]   && c_beh === ec[0]) begin
            if (ia == ib && ic == 0)      // print a sample
              $display("%0d %0d %0d  |  %b %0d %0d %0d  |  %0d%0d  PASS", ia, ib, ic,
                       c_str, s_str, s_df, s_beh, ec, es);
          end else begin
            $display("%0d %0d %0d  |  FAIL str=%b%0d df=%b%0d beh=%b%0d expected %0d%0d", ia, ib, ic,
                     c_str, s_str, c_df, s_df, c_beh, s_beh, ec, es);
            errors = errors + 1;
          end
        end
    $display("checked %0d input combinations", count);
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
