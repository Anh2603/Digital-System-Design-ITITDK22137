module moore1010(input clk,reset,x, output y);
    localparam S0=3'd0,S1=3'd1,S2=3'd2,S3=3'd3,S4=3'd4;
    reg [2:0] state,next;
    always @(posedge clk or posedge reset)
        if(reset) state<=S0; else state<=next;
    always @(*) begin
        case(state)
            S0: next=x?S1:S0;
            S1: next=x?S1:S2;
            S2: next=x?S3:S0;
            S3: next=x?S1:S4;
            S4: next=x?S3:S0;
            default: next=S0;
        endcase
    end
    assign y=(state==S4);
endmodule
