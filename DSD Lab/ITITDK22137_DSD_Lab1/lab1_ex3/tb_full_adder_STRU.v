`timescale 1ns/1ps

module tb_full_adder_STRU;

    reg a, b, cin;
    wire Sum, Carry;

    full_adder_STRU DUT(
        .a(a),
        .b(b),
        .cin(cin),
        .Sum(Sum),
        .Carry(Carry)
    );

    initial begin
        a=0; b=0; cin=0; #10;
        a=0; b=0; cin=1; #10;
        a=0; b=1; cin=0; #10;
        a=0; b=1; cin=1; #10;
        a=1; b=0; cin=0; #10;
        a=1; b=0; cin=1; #10;
        a=1; b=1; cin=0; #10;
        a=1; b=1; cin=1; #10;
    end

endmodule