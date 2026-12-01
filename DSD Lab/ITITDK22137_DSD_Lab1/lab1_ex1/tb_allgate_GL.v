`timescale 1ns/1ps

module tb_allgate_GL;

    reg a, b;

    wire yand, yor, ynot;
    wire ynand, ynor, yxor, yxnor;

    allgate_GL DUT (
        .a(a),
        .b(b),
        .yand(yand),
        .yor(yor),
        .ynot(ynot),
        .ynand(ynand),
        .ynor(ynor),
        .yxor(yxor),
        .yxnor(yxnor)
    );

    initial begin
        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $stop;
    end

endmodulevlog tb_allgate_GL.v