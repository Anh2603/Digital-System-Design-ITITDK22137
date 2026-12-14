module gcd6(input clk,reset,start, input [5:0] a,b,
            output reg [5:0] gcd, output done);
    localparam IDLE=2'd0,RUN=2'd1,DONE=2'd2;
    reg [1:0] state;
    reg [5:0] x,y;
    assign done=(state==DONE);
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            state<=IDLE; x<=0; y<=0; gcd<=0;
        end else begin
            case(state)
                IDLE: if(start) begin x<=a; y<=b; state<=RUN; end
                RUN: if(x==0) begin gcd<=y; state<=DONE; end
                     else if(y==0 || x==y) begin gcd<=x; state<=DONE; end
                     else if(x>y) x<=x-y;
                     else y<=y-x;
                DONE: if(!start) state<=IDLE;
                default: state<=IDLE;
            endcase
        end
    end
endmodule
