module lab1_ex6(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    mux41_df DUT(
        .i0(SW[0]),
        .i1(SW[1]),
        .i2(SW[2]),
        .i3(SW[3]),
        .s0(SW[4]),
        .s1(SW[5]),
        .y(LEDG[0])
    );

    assign LEDG[7:1] = 7'b0000000;

endmodule