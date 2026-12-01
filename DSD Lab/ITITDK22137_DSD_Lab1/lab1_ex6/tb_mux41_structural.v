`timescale 1ns/1ps

module tb_mux41_structural;

    reg i0, i1, i2, i3;
    reg s0, s1;
    wire y;

    mux41_structural DUT(
        .i0(i0),
        .i1(i1),
        .i2(i2),
        .i3(i3),
        .s0(s0),
        .s1(s1),
        .y(y)
    );

    initial begin
        // Figure 123: Select i0, output 0
        i0=0; i1=1; i2=1; i3=1; s0=0; s1=0; #10;

        // Figure 124: Select i0, output 1
        i0=1; i1=0; i2=0; i3=0; s0=0; s1=0; #10;

        // Figure 125: Select i1, output 0
        i0=1; i1=0; i2=1; i3=1; s0=1; s1=0; #10;

        // Figure 126: Select i1, output 1
        i0=0; i1=1; i2=0; i3=0; s0=1; s1=0; #10;

        // Figure 127: Select i2, output 0
        i0=1; i1=1; i2=0; i3=1; s0=0; s1=1; #10;

        // Figure 128: Select i2, output 1
        i0=0; i1=0; i2=1; i3=0; s0=0; s1=1; #10;

        // Figure 129: Select i3, output 0
        i0=1; i1=1; i2=1; i3=0; s0=1; s1=1; #10;

        // Figure 130: Select i3, output 1
        i0=0; i1=0; i2=0; i3=1; s0=1; s1=1; #10;
    end

endmodule