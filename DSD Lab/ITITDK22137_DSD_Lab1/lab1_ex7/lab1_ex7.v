module lab1_ex7(SW, KEY, LEDG, LEDR);

    input [17:0] SW;
    input [3:0] KEY;

    output [7:0] LEDG;
    output [17:0] LEDR;

    wire [3:0] S;

    assign LEDR = SW;

    // Select signals
    assign S[0] = SW[16];
    assign S[1] = SW[17];
    assign S[2] = ~KEY[0];
    assign S[3] = ~KEY[1];

    // 16:1 Multiplexer
    mux161_structural DUT(
        .D(SW[15:0]),
        .S(S),
        .Y(LEDG[0])
    );

    assign LEDG[7:1] = 7'b0000000;

endmodule