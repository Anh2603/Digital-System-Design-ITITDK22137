module Four_bit_Adder_DF(A, B, Cin, Sum, Cout);

    input [3:0] A, B;
    input Cin;

    output [3:0] Sum;
    output Cout;

    wire [4:0] temp;

    assign temp = {1'b0, A} + {1'b0, B} + Cin;

    assign Sum = temp[3:0];
    assign Cout = temp[4];

endmodule