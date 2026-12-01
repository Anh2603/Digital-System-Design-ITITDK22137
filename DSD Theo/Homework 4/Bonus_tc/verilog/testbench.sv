`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// Bonus testbench: 8 numbers, LSB first; z sampled 1 ns after x changes (before the next rising edge)
module tb;
  reg  clk = 1'b0, rst, x;
  wire z_str, z_df, z_beh;
  reg  [7:0] nums [0:7];
  reg  [7:0] n, o_str, o_df, o_beh, e;
  integer k, j, errors = 0;

  tc_str u1 (clk, rst, x, z_str);
  tc_df  u2 (clk, rst, x, z_df);
  tc_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    nums[0] = 8'h01; nums[1] = 8'h05; nums[2] = 8'h14; nums[3] = 8'h80;
    nums[4] = 8'h00; nums[5] = 8'hFF; nums[6] = 8'h6C; nums[7] = 8'h37;
    rst = 1'b0; x = 1'b0;
    $display("   n   | out(str) out(df) out(beh) | expected (256-n) mod 256");
    for (k = 0; k < 8; k = k + 1) begin
      n = nums[k];
      @(negedge clk);
      rst = 1'b1; x = 1'b0; #2 rst = 1'b0;          // rst pulsed before each number
      for (j = 0; j < 8; j = j + 1) begin
        if (j > 0) @(negedge clk);
        x = n[j];                                    // LSB first
        #1;                                          // sample 1 ns after x changes
        o_str[j] = z_str; o_df[j] = z_df; o_beh[j] = z_beh;
        @(posedge clk);                              // state updates here
      end
      e = (256 - n) % 256;
      if (o_str === e && o_df === e && o_beh === e)
        $display(" $%h  |   $%h      $%h     $%h    |  $%h  PASS", n, o_str, o_df, o_beh, e);
      else begin
        $display(" $%h  |   $%h      $%h     $%h    |  $%h  FAIL", n, o_str, o_df, o_beh, e);
        errors = errors + 1;
      end
    end
    $display("checked 8 numbers");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
