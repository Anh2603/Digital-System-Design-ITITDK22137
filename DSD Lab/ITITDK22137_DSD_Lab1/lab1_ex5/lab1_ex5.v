module lab1_ex5(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    mux21_structural DUT(
        .i0(SW[0]),
        .i1(SW[1]),
        .sel(SW[2]),
        .y(LEDG[0])
    );

    assign LEDG[7:1] = 7'b0000000;

endmodule