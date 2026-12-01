// DSD Homework 4B - F05
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module washer_onehot(input clk,reset,start,full,tdone,empty,
 output valve_in,motor,valve_out,spin,tstart);
 localparam [4:0] IDLE=5'b00001,FILL=5'b00010,WASH=5'b00100,
                  DRAIN=5'b01000,SPIN=5'b10000;
 reg [4:0] state,next_state;
 always @(posedge clk)begin if(reset)state<=IDLE;else state<=next_state;end
 always @* begin
  next_state=state;
  case(state)
   IDLE:if(start)next_state=FILL;
   FILL:if(full)next_state=WASH;
   WASH:if(tdone)next_state=DRAIN;
   DRAIN:if(empty)next_state=SPIN;
   SPIN:if(tdone)next_state=IDLE;
   default:next_state=IDLE;
  endcase
 end
 assign valve_in=state[1];
 assign motor=state[2]|state[4];
 assign valve_out=state[3]|state[4];
 assign spin=state[4];
 assign tstart=(state[1]&full)|(state[3]&empty);
endmodule
