`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B6 testbench: 24-bit stream with overlapping patterns, reference = 4-bit history register
module tb;
  reg  clk = 1'b0, rst, x;
  wire z_str, z_df, z_beh;
  reg  [3:0] hist;                       // reference: last four input bits
  reg  [23:0] stream = 24'b1101_1011_0101_1101_1100_1101;
  integer i, det = 0, errors = 0;

  det1101_str u1 (clk, rst, x, z_str);
  det1101_df  u2 (clk, rst, x, z_df);
  det1101_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  always @(posedge clk or posedge rst)   // reference history register
    if (rst) hist <= 4'b0000;
    else     hist <= {hist[2:0], x};

  always @(negedge clk) begin            // check on the falling edge
    if (z_str === (hist == 4'b1101) && z_df === (hist == 4'b1101) && z_beh === (hist == 4'b1101)) begin
      if (z_str) begin
        det = det + 1;
        $display("%t | x=%b hist=%b | z(str df beh)=%b%b%b | detection #%0d  PASS", $time, x, hist, z_str, z_df, z_beh, det);
      end
    end else begin
      $display("%t | x=%b hist=%b | z(str df beh)=%b%b%b | FAIL (expected %b)", $time, x, hist,
               z_str, z_df, z_beh, (hist == 4'b1101));
      errors = errors + 1;
    end
  end

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $timeformat(-9, 0, " ns", 8);
    rst = 1'b0; x = 1'b0;
    #2 rst = 1'b1; #10 rst = 1'b0;                   // asynchronous reset to S0
    for (i = 23; i >= 0; i = i - 1) begin            // apply the stream, MSB first
      x = stream[i];
      @(posedge clk); #1;
    end
    x = 1'b0;
    @(negedge clk); #1;
    $display("stream of 24 bits applied, detections = %0d (expected 5)", det);
    if (det != 5) errors = errors + 1;
    // asynchronous reset in the middle of a pattern: 1 1 0 | reset | 1  must NOT be detected
    x = 1'b1; @(posedge clk); #1; @(posedge clk); #1;
    x = 1'b0; @(posedge clk); #1;
    #1 rst = 1'b1; #1 rst = 1'b0;
    x = 1'b1; @(posedge clk); #1;
    x = 1'b0; repeat (3) begin @(posedge clk); #1; end
    $display("pattern interrupted by an asynchronous reset: no extra detection, total = %0d", det);
    if (det != 5) errors = errors + 1;
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
