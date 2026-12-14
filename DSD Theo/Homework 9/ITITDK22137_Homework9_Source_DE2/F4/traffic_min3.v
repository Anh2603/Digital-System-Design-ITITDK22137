module traffic_min3(input clk,reset,TA,TB, output reg [1:0] LA,LB);
    localparam A1=3'd0,A2=3'd1,A3=3'd2,AY=3'd3,BG=3'd4,BY=3'd5;
    localparam RED=2'b00,YELLOW=2'b01,GREEN=2'b10;
    reg [2:0] state,next;
    always @(posedge clk or posedge reset)
        if(reset) state<=A1; else state<=next;
    always @(*) begin
        case(state)
            A1: next=A2;
            A2: next=A3;
            A3: next=TA?A3:AY;
            AY: next=BG;
            BG: next=TB?BG:BY;
            BY: next=A1;
            default: next=A1;
        endcase
    end
    always @(*) begin
        LA=RED; LB=RED;
        case(state)
            A1,A2,A3: LA=GREEN;
            AY: LA=YELLOW;
            BG: LB=GREEN;
            BY: LB=YELLOW;
            default: begin LA=RED; LB=RED; end
        endcase
    end
endmodule
