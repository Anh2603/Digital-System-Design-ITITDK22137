`timescale 1ns/1ps
module traffic_fsm(input logic clk,rst_n,car,
                   output logic [2:0] light,output logic [3:0] timer);
  typedef enum logic [2:0] { GREEN=3'b001,YELLOW=3'b010,RED=3'b100 } st_t;
  st_t st;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin st<=GREEN; timer<=0; end
    else begin
      case (st)
        GREEN: begin
          if (car && timer>=3) begin st<=YELLOW; timer<=0; end
          else timer<=timer+1'b1;
        end
        YELLOW: begin
          if (timer==1) begin
`ifdef BUG
            if (car) st<=st_t'(3'b110); // Intentional illegal: RED and YELLOW.
            else st<=RED;
`else
            st<=RED;
`endif
            timer<=0;
          end else timer<=timer+1'b1;
        end
        RED: begin
          if (timer==2) begin st<=GREEN; timer<=0; end
          else timer<=timer+1'b1;
        end
        default: begin st<=GREEN; timer<=0; end
      endcase
    end
  end
  assign light=st;
endmodule
