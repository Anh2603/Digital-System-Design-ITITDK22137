`timescale 1ns/1ps
// tb_soc.v  Lab Exercises 10 and 11: runs a program on the complete SoC (soc_top.v).
//   +define+HEX=... selects the program; the UART text is printed by uart_monitor;
//   a bus monitor counts the transfers to every slave.
`ifndef HEX
`define HEX "sw/build/lab11_main_sim.hex"
`endif
`ifndef WAVE_FILE
`define WAVE_FILE "sim/tb_soc.vcd"
`endif
module tb_soc;
  localparam CPB = 16;
  reg clk = 1, reset = 1; reg [15:0] sw = 16'hA5C3;
  wire [15:0] led; wire txd, irq; wire [31:0] instret;
  soc_top #(.INIT(`HEX), .CPB(CPB)) dut (clk, reset, sw, led, txd, irq, instret);
  uart_monitor #(.CPB(CPB)) mon (txd);
  always #5 clk = ~clk;
  integer n_instr, n_cyc, code;
  integer cycles = 0, n_ram = 0, n_gpio = 0, n_timer = 0, n_uart = 0, n_pop = 0;
  always @(posedge clk) if (!reset) begin
    cycles = cycles + 1;
    if (dut.valid && dut.ready) begin
      if (dut.sel_ram) n_ram = n_ram + 1;      if (dut.sel_gpio) n_gpio = n_gpio + 1;
      if (dut.sel_timer) n_timer = n_timer + 1; if (dut.sel_uart) n_uart = n_uart + 1;
      if (dut.sel_pop) n_pop = n_pop + 1;
      if (dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
        n_instr = instret; n_cyc = cycles; code = dut.wdata;
        #(CPB * 10 * 12);                                   // let the monitor print the last character
        $display("--------------------------------------------------------------");
        $display("program returned %0d: %0d instructions, %0d cycles, CPI = %0d.%02d", code, n_instr, n_cyc,
                 n_cyc / n_instr, (n_cyc * 100 / n_instr) % 100);
        $display("bus transfers: RAM %0d, GPIO %0d, TIMER %0d, UART %0d, POPCOUNT %0d; LED = %h", n_ram, n_gpio, n_timer, n_uart, n_pop, led);
        if (code == 0) $display("PASS tb_soc"); else $display("FAIL tb_soc");
        $finish;
      end
    end
  end
  initial begin $dumpfile(`WAVE_FILE); $dumpvars(0, tb_soc); #22 reset = 0; #8000000 $display("TIMEOUT"); $finish; end
endmodule
