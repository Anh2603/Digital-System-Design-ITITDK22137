`timescale 1ns/1ps
// tb_brcmp.v  Lab Exercise 1: all six branch conditions, directed corner cases and random values
module tb_brcmp;
  reg [31:0] a, b; reg [2:0] f3; wire taken;
  brcmp dut (a, b, f3, taken);
  integer i, k, errors = 0, checks = 0;
  reg [2:0] fs [0:5];
  function model(input [31:0] a, b, input [2:0] f);
    case (f)
      3'b000: model = a == b;  3'b001: model = a != b;
      3'b100: model = (a[31] != b[31]) ? a[31] : (a < b);
      3'b101: model = !((a[31] != b[31]) ? a[31] : (a < b));
      3'b110: model = a < b;   3'b111: model = !(a < b);
      default: model = 0;
    endcase
  endfunction
  task check(input [31:0] x, y, input [2:0] f);
    begin a = x; b = y; f3 = f; #1; checks = checks + 1;
      if (taken !== model(x, y, f)) begin errors = errors + 1; $display("MISMATCH a=%h b=%h f3=%b taken=%b", a, b, f3, taken); end end
  endtask
  initial begin
    fs[0] = 0; fs[1] = 1; fs[2] = 4; fs[3] = 5; fs[4] = 6; fs[5] = 7;
    for (k = 0; k < 6; k = k + 1) begin
      check(5, 5, fs[k]); check(32'hFFFFFFFF, 1, fs[k]); check(1, 32'hFFFFFFFF, fs[k]); check(32'h80000000, 32'h7FFFFFFF, fs[k]);
    end
    for (i = 0; i < 3000; i = i + 1) for (k = 0; k < 6; k = k + 1) check($random, (i % 7 == 0) ? a : $random, fs[k]);
    $display("%0d checks, %0d errors", checks, errors);
    if (errors == 0) $display("PASS tb_brcmp"); else $display("FAIL tb_brcmp");
    $finish;
  end
endmodule
