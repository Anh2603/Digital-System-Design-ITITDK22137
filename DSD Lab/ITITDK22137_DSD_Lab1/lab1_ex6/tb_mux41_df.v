`timescale 1ns/1ps

module tb_mux41_df;

    reg i0, i1, i2, i3;
    reg s0, s1;
    wire y;

    mux41_df DUT(
        .i0(i0),
        .i1(i1),
        .i2(i2),
        .i3(i3),
        .s0(s0),
        .s1(s1),
        .y(y)
    );

    initial begin
        // Test 1: Select i0, output 0
        i0=0; i1=1; i2=1; i3=1; s0=0; s1=0; #10;

        // Test 2: Select i0, output 1
        i0=1; i1=0; i2=0; i3=0; s0=0; s1=0; #10;

        // Test 3: Select i1, output 0
        i0=1; i1=0; i2=1; i3=1; s0=1; s1=0; #10;

        // Test 4: Select i1, output 1
        i0=0; i1=1; i2=0; i3=0; s0=1; s1=0; #10;

        // Test 5: Select i2, output 0
        i0=1; i1=1; i2=0; i3=1; s0=0; s1=1; #10;

        // Test 6: Select i2, output 1
        i0=0; i1=0; i2=1; i3=0; s0=0; s1=1; #10;

        // Test 7: Select i3, output 0
        i0=1; i1=1; i2=1; i3=0; s0=1; s1=1; #10;

        // Test 8: Select i3, output 1
        i0=0; i1=0; i2=0; i3=1; s0=1; s1=1; #10;
    end

endmodule