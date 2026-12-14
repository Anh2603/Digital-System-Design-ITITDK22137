`timescale 1ns/1ps
// tb_axil.v  AXI4-Lite master model: writes with address first, data first and both together,
// random response delays, and a protocol checker (VALID must stay high until READY)
module tb_axil;
  reg aclk = 0, aresetn = 0;
  reg [3:0] awaddr = 0, araddr = 0; reg awvalid = 0, wvalid = 0, bready = 0, arvalid = 0, rready = 0;
  reg [31:0] wdata = 0; reg [3:0] wstrb = 0;
  wire awready, wready, bvalid, arready, rvalid; wire [1:0] bresp, rresp; wire [31:0] rdata;
  axil_regs dut (aclk, aresetn, awaddr, awvalid, awready, wdata, wstrb, wvalid, wready, bresp, bvalid, bready,
                 araddr, arvalid, arready, rdata, rresp, rvalid, rready);
  always #5 aclk = ~aclk;
  integer errors = 0, nw = 0, nr = 0, viol = 0;
 
  // protocol checker: once VALID is high it must stay high until READY (AXI rule)
  reg pv_aw = 0, pv_w = 0, pv_ar = 0, pv_b = 0, pv_r = 0;
  always @(posedge aclk) begin
    if (pv_aw && !awvalid) viol = viol + 1;  pv_aw <= awvalid && !awready;
    if (pv_w  && !wvalid)  viol = viol + 1;  pv_w  <= wvalid  && !wready;
    if (pv_ar && !arvalid) viol = viol + 1;  pv_ar <= arvalid && !arready;
    if (pv_b  && !bvalid)  viol = viol + 1;  pv_b  <= bvalid  && !bready;
    if (pv_r  && !rvalid)  viol = viol + 1;  pv_r  <= rvalid  && !rready;
  end
 
  task axi_write(input [3:0] a, input [31:0] d, input [1:0] order, input integer bdelay);
    integer da, dw;
    begin
      da = (order == 2) ? 2 : 0;                     // 0: together, 1: address first, 2: data first
      dw = (order == 1) ? 2 : 0;
      @(negedge aclk);
      fork
        begin                                        // write address channel
          repeat (da) @(negedge aclk);
          awaddr = a; awvalid = 1;
          @(posedge aclk); while (!awready) @(posedge aclk);
          #1 awvalid = 0;
        end
        begin                                        // write data channel
          repeat (dw) @(negedge aclk);
          wdata = d; wstrb = 4'hF; wvalid = 1;
          @(posedge aclk); while (!wready) @(posedge aclk);
          #1 wvalid = 0;
        end
      join
      repeat (bdelay) @(negedge aclk);
      bready = 1;                                    // write response channel
      @(posedge aclk); while (!bvalid) @(posedge aclk);
      #1 bready = 0; nw = nw + 1;
    end
  endtask
  task axi_read(input [3:0] a, output [31:0] d, input integer rdelay);
    begin
      @(negedge aclk); araddr = a; arvalid = 1;
      @(posedge aclk); while (!arready) @(posedge aclk);
      #1 arvalid = 0;
      repeat (rdelay) @(negedge aclk);
      rready = 1;
      @(posedge aclk); while (!rvalid) @(posedge aclk);
      d = rdata; #1 rready = 0; nr = nr + 1;
    end
  endtask
 
  reg [31:0] model [0:3], d; integer i, a;
  initial begin
    $dumpfile("sim/tb_axil.vcd"); $dumpvars(0, tb_axil);
    for (i = 0; i < 4; i = i + 1) model[i] = 0;
    #22 aresetn = 1;
    axi_write(4'h0, 32'hCAFE0000, 0, 0);       // demonstration: three orders
    axi_write(4'h4, 32'h0000BEEF, 1, 2);
    axi_write(4'h8, 32'h12345678, 2, 1);
    model[0] = 32'hCAFE0000; model[1] = 32'h0000BEEF; model[2] = 32'h12345678;
    axi_read(4'h4, d, 2); if (d !== 32'h0000BEEF) errors = errors + 1;
    for (i = 0; i < 300; i = i + 1) begin
      a = $random & 3;
      if ($random & 1) begin
        d = $random; axi_write(a << 2, d, $unsigned($random) % 3, $unsigned($random) % 3); model[a] = d;
      end else begin
        axi_read(a << 2, d, $unsigned($random) % 3); if (d !== model[a]) errors = errors + 1;
      end
    end
    $display("%0d writes (address first, data first, together) and %0d reads with random delays", nw, nr);
    $display("data errors: %0d   protocol violations (VALID dropped before READY): %0d", errors, viol);
    if (errors == 0 && viol == 0) $display("PASS tb_axil"); else $display("FAIL tb_axil");
    $finish;
  end
endmodule
