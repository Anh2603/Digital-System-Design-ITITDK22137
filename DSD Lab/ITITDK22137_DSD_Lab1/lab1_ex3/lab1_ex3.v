module lab1_ex3(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    full_adder_STRU DUT(
        .a(SW[0]),
        .b(SW[1]),
        .cin(SW[2]),
        .Sum(LEDG[0]),
        .Carry(LEDG[1])
    );

    assign LEDG[7:2] = 6'b000000;

endmodule