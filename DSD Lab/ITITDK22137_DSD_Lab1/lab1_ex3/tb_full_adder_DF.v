`timescale 1ns/1ps

module tb_full_adder_DF;

    reg a, b, cin;
    wire S, Cout;

    full_adder_DF DUT(
        .a(a),
        .b(b),
        .cin(cin),
        .S(S),
        .Cout(Cout)
    );

    initial begin
        a = 0; b = 0; cin = 0;
        #10;
        a = 0; b = 0; cin = 1;
        #10;
        a = 0; b = 1; cin = 0;
        #10;
        a = 0; b = 1; cin = 1;
        #10;
        a = 1; b = 0; cin = 0;
        #10;
        a = 1; b = 0; cin = 1;
        #10;
        a = 1; b = 1; cin = 0;
        #10;
        a = 1; b = 1; cin = 1;
        #10;
    end

endmodule