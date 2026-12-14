`timescale 1ns/1ps
// tb_lsu.v  Lab Exercise 3: store alignment and load extension for every size and every byte offset
module tb_lsu;
  reg [2:0] f3; reg [1:0] off; reg [31:0] rs2, rdata;
  wire [31:0] wdata, ldata; wire [3:0] wstrb;
  lsu dut (f3, off, rs2, wdata, wstrb, rdata, ldata);
  integer i, errors = 0, checks = 0;
  reg [31:0] eld; reg [3:0] estr; reg [7:0] byt; reg [15:0] half;
  initial begin
    $display(" f3  off  rs2       -> wstrb wdata    | rdata    -> ldata");
    rs2 = 32'h8899AABB; rdata = 32'hF1E2D384;
    // all legal (aligned) combinations: bytes at offsets 0-3, halves at 0 and 2, words at 0
    for (i = 0; i < 13; i = i + 1) begin
      case (i)
        0, 1, 2, 3:   begin f3 = 3'b000; off = i; end          // lb / sb
        4, 5, 6, 7:   begin f3 = 3'b100; off = i - 4; end      // lbu
        8, 9:         begin f3 = 3'b001; off = (i - 8) * 2; end   // lh / sh
        10, 11:       begin f3 = 3'b101; off = (i - 10) * 2; end  // lhu
        default:      begin f3 = 3'b010; off = 0; end          // lw / sw
      endcase
      #1; checks = checks + 1;
      // expected store byte enables
      estr = (f3[1:0] == 2'b00) ? (4'b0001 << off) : (f3[1:0] == 2'b01) ? (off[1] ? 4'b1100 : 4'b0011) : 4'b1111;
      // expected load value
      byt = rdata >> (8 * off); half = rdata >> (8 * off);
      case (f3)
        3'b000: eld = {{24{byt[7]}}, byt};   3'b100: eld = {24'b0, byt};
        3'b001: eld = {{16{half[15]}}, half}; 3'b101: eld = {16'b0, half};
        default: eld = rdata;
      endcase
      if (wstrb !== estr || ldata !== eld) begin errors = errors + 1; $display("MISMATCH f3=%b off=%0d", f3, off); end
      // the selected bytes of wdata must contain the low bytes of rs2
      if (wstrb[off] && wdata[8*off +: 8] !== rs2[7:0]) begin errors = errors + 1; $display("MISMATCH wdata"); end
      $display(" %b  %0d   %h -> %b  %h | %h -> %h", f3, off, rs2, wstrb, wdata, rdata, ldata);
    end
    $display("%0d combinations of size, sign and offset, %0d errors", checks, errors);
    if (errors == 0) $display("PASS tb_lsu"); else $display("FAIL tb_lsu");
    $finish;
  end
endmodule
