`timescale 1ns/1ps
// Independently reconstructed combinational DUTs for HW7 Example 01.
module inv1(input logic a, output logic y);
  assign y = ~a;
endmodule
module mux2(input logic a,b,sel, output logic y);
  assign y = sel ? b : a;
endmodule
module add4(input logic [3:0] a,b, output logic [4:0] sum);
  assign sum = {1'b0,a} + {1'b0,b};
endmodule
module cmp4(input logic [3:0] a,b, output logic eq,gt,lt);
  assign eq = (a == b);
  assign gt = (a > b);
  assign lt = (a < b);
endmodule
module alu8(input logic [7:0] p,q, input logic [2:0] op,
            output logic [7:0] r);
  always_comb begin
    case (op)
      3'd0: r = p + q;
      3'd1: r = p - q;
      3'd2: r = p & q;
      3'd3: r = p | q;
      3'd4: r = p ^ q;
`ifdef BUG
      3'd5: r = 8'hff;  // Intentionally wrong: undefined opcodes must return 0.
`endif
      default: r = 8'h00;
    endcase
  end
endmodule
