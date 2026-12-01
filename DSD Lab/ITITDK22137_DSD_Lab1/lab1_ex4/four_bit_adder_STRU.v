module four_bit_adder_STRU(
    input cin,
    input [3:0] a, b,
    output [3:0] s,
    output cout
);

    wire [2:0] w_carry;

    full_adder_STRU C1(
        .a(a[0]),
        .b(b[0]),
        .cin(cin),
        .Sum(s[0]),
        .Carry(w_carry[0])
    );

    full_adder_STRU C2(
        .a(a[1]),
        .b(b[1]),
        .cin(w_carry[0]),
        .Sum(s[1]),
        .Carry(w_carry[1])
    );

    full_adder_STRU C3(
        .a(a[2]),
        .b(b[2]),
        .cin(w_carry[1]),
        .Sum(s[2]),
        .Carry(w_carry[2])
    );

    full_adder_STRU C4(
        .a(a[3]),
        .b(b[3]),
        .cin(w_carry[2]),
        .Sum(s[3]),
        .Carry(cout)
    );

endmodule