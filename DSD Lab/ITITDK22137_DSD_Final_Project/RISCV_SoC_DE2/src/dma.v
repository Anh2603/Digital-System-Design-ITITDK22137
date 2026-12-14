`timescale 1ns/1ps
// dma.v  DMA controller: copies LEN words from SRC to DST without the processor
//   slave port  (processor programs it): 0x0 SRC, 0x4 DST, 0x8 LEN, 0xC CTRL (write 1 = start; read bit 0 = busy, bit 1 = done)
//   master port (DMA moves data):        simple valid/ready bus, as used by the processor
// Control FSM: IDLE -> READ -> WRITE -> ... -> DONE
module dma (input clk, reset,
  input s_valid, input [3:0] s_addr, input [31:0] s_wdata, input s_write, output reg s_ready, output reg [31:0] s_rdata,
  output reg m_valid, output reg [31:0] m_addr, output reg [31:0] m_wdata, output reg m_write, input m_ready, input [31:0] m_rdata,
  output irq);
  localparam IDLE = 2'd0, READ = 2'd1, WRITE = 2'd2, DONE = 2'd3;
  reg [1:0]  state;
  reg [31:0] src, dst, len, buffer;
  reg        done;
  assign irq = done;
  always @(posedge clk or posedge reset)
    if (reset) begin
      state <= IDLE; src <= 0; dst <= 0; len <= 0; done <= 0; s_ready <= 0; s_rdata <= 0;
      m_valid <= 0; m_write <= 0; m_addr <= 0; m_wdata <= 0;
    end else begin
      // ------------------------------------------ slave port: registers
      s_ready <= s_valid & ~s_ready;
      if (s_valid & ~s_ready) begin
        if (s_write)
          case (s_addr)
            4'h0: src <= s_wdata;
            4'h4: dst <= s_wdata;
            4'h8: len <= s_wdata;
            4'hC: if (s_wdata[0] && state == IDLE && len != 0) begin done <= 0; state <= READ; end
          endcase
        s_rdata <= (s_addr == 4'h0) ? src : (s_addr == 4'h4) ? dst : (s_addr == 4'h8) ? len : {30'b0, done, state != IDLE};
      end
      // ------------------------------------------ master port: the transfer FSM
      case (state)
        READ:  begin
                 m_valid <= 1; m_write <= 0; m_addr <= src;
                 if (m_valid && m_ready) begin m_valid <= 0; buffer <= m_rdata; state <= WRITE; end
               end
        WRITE: begin
                 m_valid <= 1; m_write <= 1; m_addr <= dst; m_wdata <= buffer;
                 if (m_valid && m_ready) begin
                   m_valid <= 0; m_write <= 0; src <= src + 4; dst <= dst + 4; len <= len - 1;
                   state <= (len == 1) ? DONE : READ;
                 end
               end
        DONE:  begin done <= 1; state <= IDLE; end
        default: ;
      endcase
    end
endmodule
