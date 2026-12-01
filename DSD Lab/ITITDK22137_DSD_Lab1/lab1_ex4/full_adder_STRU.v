module full_adder_STRU(
    input a, b, cin,
    output Sum, Carry
);

    wire x, y, z;

    xor g1(x, a, b);
    xor g2(Sum, x, cin);

    and g3(y, x, cin);
    and g4(z, a, b);

    or g5(Carry, y, z);

endmodule