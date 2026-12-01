module lab1_ex1(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    allgate_BH DUT(
        .a(SW[1]),
        .b(SW[2]),
        .yand(LEDG[6]),
        .yor(LEDG[5]),
        .ynot(LEDG[4]),
        .ynand(LEDG[3]),
        .ynor(LEDG[2]),
        .yxor(LEDG[1]),
        .yxnor(LEDG[0])
    );

    assign LEDG[7] = 1'b0;

endmodule