`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B5 testbench: 100 MHz clock, reset, 15 shifts, hold, load+shift, lock-up, async reset between edges.
// A reference model written in the testbench is compared with the 3 models on every falling edge.
module tb;
  reg        clk = 1'b0, rst, load, en;
  reg  [3:0] d;
  wire [3:0] q_str, q_df, q_beh;
  reg  [3:0] rq;                         // reference model
  reg  [63:0] phase;
  integer i, errors = 0;

  lfsr4_str u1 (clk, rst, load, en, d, q_str);
  lfsr4_df  u2 (clk, rst, load, en, d, q_df);
  lfsr4_beh u3 (clk, rst, load, en, d, q_beh);

  always #5 clk = ~clk;                  // 10 ns period = 100 MHz

  // reference model: integer arithmetic instead of the bit-concatenation used in the designs
  always @(posedge clk or posedge rst)
    if (rst)       rq <= 4'h1;
    else if (load) rq <= d;
    else if (en)   rq <= ((rq << 1) & 4'hF) | (((rq >> 3) ^ (rq >> 2)) & 1);

  // check on the falling edge
  always @(negedge clk) begin
    if (q_str === rq && q_df === rq && q_beh === rq)
      $display("%t | %s | rst=%b load=%b en=%b d=%h | q(str df beh)=%h %h %h | ref=%h | PASS",
               $time, phase, rst, load, en, d, q_str, q_df, q_beh, rq);
    else begin
      $display("%t | %s | rst=%b load=%b en=%b d=%h | q(str df beh)=%h %h %h | ref=%h | FAIL",
               $time, phase, rst, load, en, d, q_str, q_df, q_beh, rq);
      errors = errors + 1;
    end
  end

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $timeformat(-9, 0, " ns", 8);
    rst = 1'b0; load = 1'b0; en = 1'b0; d = 4'h0; phase = "RESET   ";
    #2 rst = 1'b1;                       // asynchronous reset
    #10 rst = 1'b0;                      // released between clock edges
    // 1) 15 shifts: q must return to 0001 after exactly 15
    phase = "SHIFT15 "; en = 1'b1;
    for (i = 1; i <= 15; i = i + 1) begin
      @(posedge clk); #1;
      if (i < 15 && q_str === 4'h1) begin
        $display("ERROR: q returned to 0001 too early (after %0d shifts)", i); errors = errors + 1;
      end
    end
    if (q_str === 4'h1) $display("q is back at 0001 after exactly 15 shifts: PASS");
    else begin $display("ERROR: q is not 0001 after 15 shifts"); errors = errors + 1; end
    // 2) shift 3 more, then hold with en = 0
    @(posedge clk); #1; @(posedge clk); #1; @(posedge clk); #1;
    phase = "HOLD    "; en = 1'b0;
    repeat (4) begin @(posedge clk); #1; end
    // 3) load 1010 and shift (load has priority over en)
    phase = "LOAD    "; load = 1'b1; en = 1'b1; d = 4'b1010;
    @(posedge clk); #1; load = 1'b0;
    phase = "SHIFT   ";
    repeat (6) begin @(posedge clk); #1; end
    // 4) load 0000: lock-up state, shifting does not help
    phase = "LOCKUP  "; load = 1'b1; d = 4'h0;
    @(posedge clk); #1; load = 1'b0;
    repeat (4) begin @(posedge clk); #1; end
    // 5) asynchronous reset between clock edges (not on an edge)
    phase = "ASYNCRST";
    @(posedge clk); #3 rst = 1'b1; #3 rst = 1'b0;
    repeat (4) begin @(posedge clk); #1; end
    @(negedge clk); #1;
    $display("checked reset, 15 shifts, hold, load, lock-up and asynchronous reset");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
