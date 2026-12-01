`timescale 1ns/1ps

module tb_four_bit_adder_STRU;

    reg cin;
    reg [3:0] a, b;
    wire [3:0] s;
    wire cout;

    four_bit_adder_STRU DUT(
        .cin(cin),
        .a(a),
        .b(b),
        .s(s),
        .cout(cout)
    );

    initial begin
        a=4'b0000; b=4'b0000; cin=0; #10;
        a=4'b0001; b=4'b0010; cin=0; #10;
        a=4'b0011; b=4'b0101; cin=0; #10;
        a=4'b0111; b=4'b0001; cin=0; #10;
        a=4'b1111; b=4'b0001; cin=0; #10;
        a=4'b1010; b=4'b0101; cin=0; #10;
        a=4'b1111; b=4'b1111; cin=0; #10;
        a=4'b1111; b=4'b0000; cin=1; #10;
    end

endmodule