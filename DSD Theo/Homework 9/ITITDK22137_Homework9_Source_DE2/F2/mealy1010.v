module mealy1010(input clk,reset,x, output y);
    localparam S0=2'd0,S1=2'd1,S2=2'd2,S3=2'd3;
    reg [1:0] state,next;
    always @(posedge clk or posedge reset)
        if(reset) state<=S0; else state<=next;
    always @(*) begin
        case(state)
            S0: next=x?S1:S0;
            S1: next=x?S1:S2;
            S2: next=x?S3:S0;
            S3: next=x?S1:S2;
            default: next=S0;
        endcase
    end
    assign y=(state==S3) && !x;
endmodule
