`timescale 1ns/1ps

module tb_mux161_structural;

    reg [15:0] D;
    reg [3:0] S;
    wire Y;

    integer k;

    mux161_structural DUT(
        .D(D),
        .S(S),
        .Y(Y)
    );

    initial begin
        // Fixed input pattern
        D = 16'b1010_0101_1100_0011;

        // Test all 16 selection states
        for (k = 0; k < 16; k = k + 1) begin
            S = k;
            #10;

            if (Y !== D[S])
                $display("ERROR: S=%b, Y=%b", S, Y);
        end
    end

endmodule