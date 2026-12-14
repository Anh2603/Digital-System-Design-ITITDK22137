module bcd_counter #(parameter [3:0] LIMIT=4'd9)
    (input clk,reset, output reg [3:0] q);
    always @(posedge clk or posedge reset)
        if(reset) q<=4'd0;
        else if(q==LIMIT) q<=4'd0;
        else q<=q+4'd1;
endmodule
