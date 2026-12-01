`timescale 1ns/1ps

module tb_Four_bit_Adder_DF;

    reg [3:0] A, B;
    reg Cin;

    wire [3:0] Sum;
    wire Cout;

    Four_bit_Adder_DF DUT(
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    initial begin
        A=4'b0000; B=4'b0000; Cin=0; #10;
        A=4'b0001; B=4'b0010; Cin=0; #10;
        A=4'b0011; B=4'b0101; Cin=0; #10;
        A=4'b0111; B=4'b0001; Cin=0; #10;
        A=4'b1111; B=4'b0001; Cin=0; #10;
        A=4'b1010; B=4'b0101; Cin=0; #10;
        A=4'b1111; B=4'b1111; Cin=0; #10;
        A=4'b1111; B=4'b0000; Cin=1; #10;
    end

endmodule