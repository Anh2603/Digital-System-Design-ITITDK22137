`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B1 - 4-bit prime detector: p = n3'n2'n1 + n3'n1n0 + n2n1'n0 + n2'n1n0

// ---- structural: gate primitives (Figure 4) ----
module prime4_str (input wire [3:0] n, output wire p);
  wire n3b, n2b, n1b, t1, t2, t3, t4;
  not g0 (n3b, n[3]);
  not g1 (n2b, n[2]);
  not g2 (n1b, n[1]);
  and g3 (t1, n3b, n2b, n[1]);       // n3'n2'n1
  and g4 (t2, n3b, n[1], n[0]);      // n3'n1n0
  and g5 (t3, n[2], n1b, n[0]);      // n2n1'n0
  and g6 (t4, n2b, n[1], n[0]);      // n2'n1n0
  or  g7 (p, t1, t2, t3, t4);
endmodule

// ---- dataflow ----
module prime4_df (input wire [3:0] n, output wire p);
  assign p = (~n[3] & ~n[2] &  n[1])
           | (~n[3] &  n[1] &  n[0])
           | ( n[2] & ~n[1] &  n[0])
           | (~n[2] &  n[1] &  n[0]);
endmodule

// ---- behavioral: case with a list of values ----
module prime4_beh (input wire [3:0] n, output reg p);
  always @(*) begin
    case (n)
      4'd2, 4'd3, 4'd5, 4'd7, 4'd11, 4'd13: p = 1'b1;
      default: p = 1'b0;
    endcase
  end
endmodule
