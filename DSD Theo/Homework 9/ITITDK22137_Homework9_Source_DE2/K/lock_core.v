module lock_core #(parameter [15:0] SECRET=16'h2026)(
    input clk,reset,confirm,key_event,
    input [3:0] digit,
    output opened,alarm,
    output reg [1:0] errors,
    output reg [2:0] count
);
    localparam ENTRY=2'd0,CHECK=2'd1,OPEN=2'd2,ALARM=2'd3;
    reg [1:0] state;
    reg [15:0] code;
    assign opened=(state==OPEN);
    assign alarm=(state==ALARM);
    always @(posedge clk) begin
        if(reset) begin
            state<=ENTRY; code<=0; count<=0; errors<=0;
        end else begin
            case(state)
                ENTRY: if(confirm && digit<=4'd9) begin
                    code<={code[11:0],digit};
                    count<=count+3'd1;
                    if(count==3'd3) state<=CHECK;
                end
                CHECK: begin
                    code<=0; count<=0;
                    if(code==SECRET) begin
                        errors<=0; state<=OPEN;
                    end else begin
                        errors<=errors+2'd1;
                        if(errors==2'd2) state<=ALARM;
                        else state<=ENTRY;
                    end
                end
                OPEN: if(key_event) state<=ENTRY;
                ALARM: state<=ALARM;
                default: state<=ENTRY;
            endcase
        end
    end
endmodule
