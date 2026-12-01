`timescale 1ns/1ps

module allgate_GL (
    input a, b,
    output yand, yor, ynot,
    output ynand, ynor, yxor, yxnor
);

    and  G1(yand, a, b);
    or   G2(yor, a, b);
    not  G3(ynot, a);
    nand G4(ynand, a, b);
    nor  G5(ynor, a, b);
    xor  G6(yxor, a, b);
    xnor G7(yxnor, a, b);

endmodule