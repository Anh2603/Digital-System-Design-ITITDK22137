module lab1_ex4(SW, LEDG, LEDR);

    input [17:0] SW;
    output [7:0] LEDG;
    output [17:0] LEDR;

    assign LEDR = SW;

    Four_bit_Adder_DF DUT(
        .A(SW[3:0]),
        .B(SW[7:4]),
        .Cin(SW[8]),
        .Sum(LEDG[3:0]),
        .Cout(LEDG[4])
    );

    assign LEDG[7:5] = 3'b000;

endmodule