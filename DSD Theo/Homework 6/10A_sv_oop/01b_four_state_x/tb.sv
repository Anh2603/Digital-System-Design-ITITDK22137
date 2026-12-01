`timescale 1ns/1ps
// HW6 E01b: run with Icarus for reliable 4-state X/Z behavior.
module tb;
  logic [3:0] l4; // intentionally uninitialized
  bit [3:0] b4;   // 2-state
  logic en, d;
  tri bus;
  assign bus = en ? d : 1'bz;
  initial begin
    $display("E01b FOUR-STATE: initial logic=%b bit=%b", l4, b4);
    l4 = 4'b10xz;
    b4 = l4;
    $display("l4=%b, copied to bit b4=%b", l4, b4);
    $display("l4 + 1 = %b", l4 + 4'd1);
    $display("l4 & 0000 = %b", l4 & 4'b0000);
    $display("l4 == 10xz = %b; l4 === 10xz = %b", l4 == 4'b10xz, l4 === 4'b10xz);
    $display("isunknown(l4) = %b", $isunknown(l4));
    if (l4 == 4'b1000) $display("IF branch: matched");
    else $display("ELSE branch: unknown equality treated as false");
    en=0; d=1; #1;
    $display("tri-state disabled bus=%b", bus);
    en=1; #1;
    $display("tri-state enabled bus=%b", bus);
    if ($isunknown(l4)) $display("CHECKER: ERROR: l4 contains X or Z");
    $finish;
  end
endmodule
