	module lab1_ex2(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    half_adder_GL DUT(
        .a(SW[0]),
        .b(SW[1]),
        .sum(LEDG[0]),
        .carry(LEDG[1])
    );

    assign LEDG[7:2] = 6'b000000;

endmodule