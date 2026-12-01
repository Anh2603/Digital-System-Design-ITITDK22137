`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B4 - One-digit BCD adder: a + b + cin -> BCD digit s, decimal carry cout
//   z = a + b + cin (5 bits: k z3 z2 z1 z0);  c = k + z3.z2 + z3.z1;  s = c ? z+6 : z;  cout = c

// ---- gate-level full adder ----
module fa_gate (input wire a, b, ci, output wire s, co);
  wire x1, a1, a2;
  xor g1 (x1, a, b);
  xor g2 (s, x1, ci);
  and g3 (a1, a, b);
  and g4 (a2, x1, ci);
  or  g5 (co, a1, a2);
endmodule

// ---- 4-bit ripple-carry adder from four full adders ----
module rca4 (input wire [3:0] a, b, input wire ci, output wire [3:0] s, output wire co);
  wire c1, c2, c3;
  fa_gate f0 (a[0], b[0], ci, s[0], c1);
  fa_gate f1 (a[1], b[1], c1, s[1], c2);
  fa_gate f2 (a[2], b[2], c2, s[2], c3);
  fa_gate f3 (a[3], b[3], c3, s[3], co);
endmodule

// ---- structural: two rca4 + correction gates (Figure 7) ----
module bcdadd_str (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [3:0] z;
  wire k, t1, t2, c, unused;
  rca4 add1 (a, b, cin, z, k);
  and  g1 (t1, z[3], z[2]);
  and  g2 (t2, z[3], z[1]);
  or   g3 (c, k, t1, t2);
  rca4 add2 (z, {1'b0, c, c, 1'b0}, 1'b0, s, unused);
  buf  g4 (cout, c);
endmodule

// ---- dataflow ----
module bcdadd_df (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [4:0] z = a + b + cin;
  wire       c = (z > 5'd9);
  wire [4:0] r = c ? z + 5'd6 : z;
  assign s    = r[3:0];
  assign cout = c;
endmodule

// ---- behavioral ----
module bcdadd_beh (input wire [3:0] a, b, input wire cin, output reg [3:0] s, output reg cout);
  reg [4:0] z;
  always @(*) begin
    z = a + b + cin;
    if (z > 9) begin
      z    = z + 6;
      cout = 1'b1;
    end else
      cout = 1'b0;
    s = z[3:0];
  end
endmodule
