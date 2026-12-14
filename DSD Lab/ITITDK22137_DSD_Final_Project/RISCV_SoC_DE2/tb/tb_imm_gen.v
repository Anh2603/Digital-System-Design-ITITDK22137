`timescale 1ns/1ps
// tb_imm_gen.v  Lab Exercise 2: 313 instructions assembled by the RISC-V assembler (tb/imm.tv)
module tb_imm_gen;
  reg [31:0] ir; wire [31:0] imm;
  imm_gen dut (ir, imm);
  reg [63:0] tv [0:999];
  integer i, n = 0, errors = 0;
  initial begin
    for (i = 0; i < 1000; i = i + 1) tv[i] = 64'hx;
    $readmemh("tb/imm.tv", tv, 0, 312);
    for (i = 0; i < 1000 && tv[i] !== 64'hx; i = i + 1) begin
      ir = tv[i][63:32]; #1; n = n + 1;
      if (imm !== tv[i][31:0]) begin errors = errors + 1; $display("MISMATCH ir=%h imm=%h expected %h", ir, imm, tv[i][31:0]); end
      else if (i < 6 || i == 240 || i == 241) $display("ok  ir=%h  opcode=%b  imm=%h", ir, ir[6:0], imm);
    end
    $display("%0d instructions (I, S, B, U, J and R formats), %0d errors", n, errors);
    if (errors == 0) $display("PASS tb_imm_gen"); else $display("FAIL tb_imm_gen");
    $finish;
  end
endmodule
