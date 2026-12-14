module decoder24(input en, input [1:0] a, output [3:0] y);
    assign y=en ? (4'b0001 << a) : 4'b0000;
endmodule
