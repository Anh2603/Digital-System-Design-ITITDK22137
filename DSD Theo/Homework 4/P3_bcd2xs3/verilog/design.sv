`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B3 - BCD to Excess-3 converter (x = b + 3 for b = 0..9; 10..15 are don't care)
//   x3 = b3 + b2b1 + b2b0
//   x2 = b2'b1 + b2'b0 + b2b1'b0'
//   x1 = b1b0 + b1'b0'
//   x0 = b0'

// ---- structural: gate primitives (Figure 6) ----
module bcd2xs3_str (input wire [3:0] b, output wire [3:0] x);
  wire b2n, b1n, b0n, t1, t2, t3, t4, t5, t6, t7;
  not g0 (b2n, b[2]);
  not g1 (b1n, b[1]);
  not g2 (b0n, b[0]);
  and g3 (t1, b[2], b[1]);
  and g4 (t2, b[2], b[0]);
  or  g5 (x[3], b[3], t1, t2);
  and g6 (t3, b2n, b[1]);
  and g7 (t4, b2n, b[0]);
  and g8 (t5, b[2], b1n, b0n);
  or  g9 (x[2], t3, t4, t5);
  and g10 (t6, b[1], b[0]);
  and g11 (t7, b1n, b0n);
  or  g12 (x[1], t6, t7);
  buf g13 (x[0], b0n);
endmodule

// ---- dataflow: minimised equations ----
module bcd2xs3_df (input wire [3:0] b, output wire [3:0] x);
  assign x[3] = b[3] | (b[2] & b[1]) | (b[2] & b[0]);
  assign x[2] = (~b[2] & b[1]) | (~b[2] & b[0]) | (b[2] & ~b[1] & ~b[0]);
  assign x[1] = (b[1] & b[0]) | (~b[1] & ~b[0]);
  assign x[0] = ~b[0];
endmodule

// ---- behavioral: b + 3 for valid digits, unknown for 10..15 ----
module bcd2xs3_beh (input wire [3:0] b, output reg [3:0] x);
  always @(*) begin
    if (b <= 4'd9) x = b + 4'd3;
    else           x = 4'bxxxx;
  end
endmodule
