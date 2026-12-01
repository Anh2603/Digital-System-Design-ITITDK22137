`timescale 1ns/1ps
// Four-entry synchronous FIFO with two optional, explicitly controlled bugs.
module fifo #(parameter int WIDTH=8,DEPTH=4)(
  input logic clk,rst_n,
  input logic wr_en,rd_en,
  input logic [WIDTH-1:0] din,
  output logic [WIDTH-1:0] dout,
  output logic full,empty,
  output logic [$clog2(DEPTH):0] count
);
  logic [WIDTH-1:0] mem[0:DEPTH-1];
  logic [$clog2(DEPTH)-1:0] wp,rp;
  logic do_wr,do_rd;
  assign do_wr=wr_en && !full;
  assign do_rd=rd_en && !empty;
  assign empty=(count==0);
`ifdef BUG_FULL
  assign full=(count==DEPTH+1); // error: fifth write is incorrectly allowed
`else
  assign full=(count==DEPTH);
`endif
  assign dout=mem[rp];
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      wp<=0;rp<=0;count<=0;
    end else begin
      if(do_wr) begin
        mem[wp]<=din;
        wp<=wp+1'b1;
      end
      if(do_rd) rp<=rp+1'b1;
      case ({do_wr,do_rd})
        2'b10: count<=count+1'b1;
        2'b01: begin
`ifdef BUG_COUNT
          // Error: read-only cycle with count==2 leaves count unchanged.
          count <= (count==2) ? count : count-1'b1;
`else
          count <= count-1'b1;
`endif
        end
        default: ;
      endcase
    end
  end
endmodule
