`timescale 1ns/1ps
// tb_alu.v  Lab Exercise 1: directed cases, then 2000 random operand pairs for every operation
module tb_alu;
  reg [31:0] a, b; reg [3:0] op; wire [31:0] y;
  alu dut (a, b, op, y);
  integer i, k, errors = 0, checks = 0;
  reg [3:0] ops [0:9];
  function [31:0] model(input [31:0] a, b, input [3:0] op);     // independent reference model
    case (op)
      4'b0000: model = a + b;                        4'b1000: model = a - b;
      4'b0001: model = a << b[4:0];                  4'b0101: model = a >> b[4:0];
      4'b1101: model = (a >> b[4:0]) | (a[31] ? ~(32'hFFFFFFFF >> b[4:0]) : 32'b0);   // sra built from srl
      4'b0010: model = (a[31] != b[31]) ? {31'b0, a[31]} : {31'b0, a < b};          // slt from unsigned compare
      4'b0011: model = {31'b0, a < b};
      4'b0100: model = a ^ b; 4'b0110: model = a | b; 4'b0111: model = a & b;
      default: model = 32'hx;
    endcase
  endfunction
  task check(input [31:0] ta, tb_, input [3:0] top, input show);
    begin
      a = ta; b = tb_; op = top; #1; checks = checks + 1;
      if (y !== model(ta, tb_, top)) begin errors = errors + 1; $display("MISMATCH a=%h b=%h op=%b y=%h expected %h", a, b, op, y, model(ta, tb_, top)); end
      else if (show) $display("ok  a=%h b=%h op=%b  y=%h", a, b, op, y);
    end
  endtask
  initial begin
    ops[0] = 4'b0000; ops[1] = 4'b1000; ops[2] = 4'b0001; ops[3] = 4'b0010; ops[4] = 4'b0011;
    ops[5] = 4'b0100; ops[6] = 4'b0101; ops[7] = 4'b1101; ops[8] = 4'b0110; ops[9] = 4'b0111;
    $display("directed cases (the rows of Table 1.2)");
    check(32'd2, 32'd3, 4'b0000, 1);                 // add
    check(32'd5, 32'd7, 4'b1000, 1);                 // sub: -2
    check(32'h12345678, 32'd4, 4'b0001, 1);          // sll
    check(32'hFFFFFFF9, 32'd4, 4'b0101, 1);          // srl
    check(32'hFFFFFFF9, 32'd4, 4'b1101, 1);          // sra
    check(32'hFFFFFFF9, 32'd2, 4'b0010, 1);          // slt  -7 < 2  -> 1
    check(32'hFFFFFFF9, 32'd2, 4'b0011, 1);          // sltu big > 2 -> 0
    check(32'h80000000, 32'h7FFFFFFF, 4'b0010, 1);   // slt: most negative < most positive -> 1
    check(32'h00FF00FF, 32'hF0F0F0F0, 4'b0111, 1);   // and
    check(32'h00FF00FF, 32'hF0F0F0F0, 4'b0110, 1);   // or
    check(32'h00FF00FF, 32'hF0F0F0F0, 4'b0100, 1);   // xor
    for (i = 0; i < 2000; i = i + 1)
      for (k = 0; k < 10; k = k + 1) check($random, (k == 2 || k == 6 || k == 7) ? ($random & 31) : $random, ops[k], 0);
    $display("%0d checks, %0d errors", checks, errors);
    if (errors == 0) $display("PASS tb_alu"); else $display("FAIL tb_alu");
    $finish;
  end
endmodule
