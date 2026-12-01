module allgate_DF (
    a, b,
    yand, yor, ynot,
    ynand, ynor, yxor, yxnor
);

    input a, b;
    output yand, yor, ynot, ynand, ynor, yxor, yxnor;

    assign yand  = a & b;
    assign yor   = a | b;
    assign ynot  = ~a;
    assign ynand = ~(a & b);
    assign ynor  = ~(a | b);
    assign yxor  = a ^ b;
    assign yxnor = ~(a ^ b);

endmodule