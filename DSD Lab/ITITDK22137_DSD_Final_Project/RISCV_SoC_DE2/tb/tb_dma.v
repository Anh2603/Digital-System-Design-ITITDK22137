`timescale 1ns/1ps
// tb_dma.v  the testbench plays the processor (programs the DMA) and a memory with random wait states
module tb_dma;
  reg clk = 0, reset = 1;
  reg s_valid = 0, s_write = 0; reg [3:0] s_addr = 0; reg [31:0] s_wdata = 0;
  wire s_ready; wire [31:0] s_rdata;
  wire m_valid, m_write, irq; wire [31:0] m_addr, m_wdata; reg m_ready = 0; reg [31:0] m_rdata = 0;
  dma dut (clk, reset, s_valid, s_addr, s_wdata, s_write, s_ready, s_rdata, m_valid, m_addr, m_wdata, m_write, m_ready, m_rdata, irq);
  always #5 clk = ~clk;
  // memory model: 1024 words, 0 to 3 wait states per transfer
  reg [31:0] mem [0:1023]; integer wait_n = 0, i, errors = 0, transfers = 0;
  always @(posedge clk) begin
    m_ready <= 0;
    if (m_valid && !m_ready) begin
      if (wait_n == 0) begin
        m_ready <= 1; transfers = transfers + 1;
        if (m_write) mem[m_addr[11:2]] <= m_wdata; else m_rdata <= mem[m_addr[11:2]];
        wait_n = $unsigned($random) % 4;
      end else wait_n = wait_n - 1;
    end
  end
  task cpu_write(input [3:0] a, input [31:0] d);
    begin @(negedge clk); s_valid = 1; s_write = 1; s_addr = a; s_wdata = d;
          @(posedge clk); while (!s_ready) @(posedge clk); #1 s_valid = 0; s_write = 0; end
  endtask
  integer t_start, t_end;
  initial begin
    $dumpfile("sim/tb_dma.vcd"); $dumpvars(0, tb_dma);
    for (i = 0; i < 1024; i = i + 1) mem[i] = (i < 256) ? 32'hA000_0000 + i * 3 : 0;
    #22 reset = 0;
    cpu_write(4'h0, 32'h0000_0000);       // SRC = word 0
    cpu_write(4'h4, 32'h0000_0800);       // DST = word 512
    cpu_write(4'h8, 64);                  // LEN = 64 words
    cpu_write(4'hC, 1);  t_start = $time; // start
    @(posedge irq); t_end = $time;
    for (i = 0; i < 64; i = i + 1) if (mem[512 + i] !== 32'hA000_0000 + i * 3) errors = errors + 1;
    if (mem[512 + 64] !== 0) errors = errors + 1;   // nothing written beyond the block
    $display("DMA copied 64 words in %0d cycles (%0d bus transfers, memory with 0-3 wait states)", (t_end - t_start) / 10, transfers);
    $display("words compared: 64, errors: %0d; done interrupt raised", errors);
    if (errors == 0) $display("PASS tb_dma"); else $display("FAIL tb_dma");
    $finish;
  end
endmodule
