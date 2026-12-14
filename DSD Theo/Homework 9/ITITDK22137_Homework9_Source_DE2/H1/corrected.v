module corrected(input clk,reset,sel, input [7:0] a,b,
                 output [7:0] y, output reg [7:0] q, output [7:0] sum);
    assign y=sel ? a : b;
    always @(posedge clk or posedge reset)
        if(reset) q<=8'd0; else q<=a+8'd1;
    assign sum=a+b;
endmodule
