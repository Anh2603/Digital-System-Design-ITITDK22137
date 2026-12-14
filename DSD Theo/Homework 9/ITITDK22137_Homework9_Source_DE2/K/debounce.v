module debounce #(parameter integer N=1000000)(
    input clk,reset,raw, output reg pulse
);
    reg s1,s2;
    reg stable;
    function integer counter_bits;
        input integer max_value;
        integer remaining;
        begin
            counter_bits=1;
            for (remaining=max_value >> 1; remaining>0; remaining=remaining >> 1)
                counter_bits=counter_bits+1;
        end
    endfunction
    localparam integer CW=counter_bits(N-1);
    localparam [CW-1:0] LAST=N-1;
    reg [CW-1:0] counter;
    always @(posedge clk) begin
        if(reset) begin
            s1<=0; s2<=0; stable<=0; counter<=0; pulse<=0;
        end else begin
            s1<=raw; s2<=s1; pulse<=0;
            if(s2==stable) counter<=0;
            else if(counter==LAST) begin
                stable<=s2; counter<=0;
                if(s2) pulse<=1;
            end else counter<=counter+1'b1;
        end
    end
endmodule
