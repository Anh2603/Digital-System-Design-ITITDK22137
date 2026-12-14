module counter60(input clk,reset,en, output reg [5:0] q,
                 output carry);
    always @(posedge clk or posedge reset)
        if(reset) q<=6'd0;
        else if(en)
            if(q==6'd59) q<=6'd0;
            else q<=q+6'd1;
    assign carry=en && (q==6'd59);
endmodule
