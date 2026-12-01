module mux161_structural(D, S, Y);

    input [15:0] D;
    input [3:0] S;
    output Y;

    wire [3:0] w;

    // First stage: 4 MUX 4:1 modules

    mux41_structural MUX0(
        .i0(D[0]),
        .i1(D[1]),
        .i2(D[2]),
        .i3(D[3]),
        .s0(S[0]),
        .s1(S[1]),
        .y(w[0])
    );

    mux41_structural MUX1(
        .i0(D[4]),
        .i1(D[5]),
        .i2(D[6]),
        .i3(D[7]),
        .s0(S[0]),
        .s1(S[1]),
        .y(w[1])
    );

    mux41_structural MUX2(
        .i0(D[8]),
        .i1(D[9]),
        .i2(D[10]),
        .i3(D[11]),
        .s0(S[0]),
        .s1(S[1]),
        .y(w[2])
    );

    mux41_structural MUX3(
        .i0(D[12]),
        .i1(D[13]),
        .i2(D[14]),
        .i3(D[15]),
        .s0(S[0]),
        .s1(S[1]),
        .y(w[3])
    );

    // Second stage: final MUX 4:1

    mux41_structural MUX4(
        .i0(w[0]),
        .i1(w[1]),
        .i2(w[2]),
        .i3(w[3]),
        .s0(S[2]),
        .s1(S[3]),
        .y(Y)
    );

endmodule