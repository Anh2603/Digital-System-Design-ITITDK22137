`timescale 1ns/1ps
module fifo #(parameter int DEPTH=4, DW=8)
  (input logic clk,rst_n,wr_en,rd_en,input logic [DW-1:0] wr_data,
   output logic [DW-1:0] rd_data,output logic full,empty);
  localparam int AW=$clog2(DEPTH), CW=$clog2(DEPTH+2);
  logic [DW-1:0] mem [0:DEPTH-1];
  logic [AW-1:0] wr_ptr,rd_ptr;
  logic [CW-1:0] count;
`ifdef BUG_FULL
  assign full=(count==DEPTH+1); // Wrong: permits a fifth item into 4 entries.
`else
  assign full=(count==DEPTH);
`endif
  assign empty=(count==0);
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin wr_ptr<=0;rd_ptr<=0;count<=0;rd_data<=0; end
    else begin
      if (wr_en && !full) begin mem[wr_ptr]<=wr_data; wr_ptr<=wr_ptr+1'b1; end
      if (rd_en && !empty) begin rd_data<=mem[rd_ptr]; rd_ptr<=rd_ptr+1'b1; end
      case ({(wr_en && !full),(rd_en && !empty)})
        2'b10: count<=count+1'b1;
        2'b01: begin
`ifdef BUG_COUNT
          if (count!=2) count<=count-1'b1; // BUG: read at count=2 never decrements.
`else
          count<=count-1'b1;
`endif
        end
        default: count<=count;
      endcase
    end
  end
endmodule
