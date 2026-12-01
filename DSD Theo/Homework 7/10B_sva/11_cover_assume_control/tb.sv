`timescale 1ns/1ps
module arbiter(input logic clk,rst_n,input logic [1:0] req,output logic [1:0] gnt);
  logic last;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin gnt<=0;last<=0; end
    else begin
      if (req==2'b11) begin
`ifdef BUG_BOTH
        gnt<=2'b11; // Deliberate mutual exclusion failure.
`else
        gnt<=last ? 2'b01 : 2'b10;
`endif
        last<=~last;
      end else gnt<=req;
    end
  end
endmodule
module tb;
  logic clk=0,rst_n=0;
  logic [1:0] req=0,gnt;
  int cov_both=0,failures=0;
  arbiter dut(.*);
  always #5 clk=~clk;
  function automatic int cyc(); return int'(($time+5)/10); endfunction
  default clocking @(posedge clk); endclocking
  default disable iff (!rst_n);

  M_REQ_HOLD: assume property (req[0] && !gnt[0] |=> req[0])
    else begin failures++; $display("cycle %2d: assume req[0] dropped without grant",cyc()); end
  A_MUTEX: assert property ($onehot0(gnt))
    else begin failures++; $display("cycle %2d: A_MUTEX two grants: %b",cyc(),gnt); end
  A_GNT_REQ: assert property ((gnt & ~$past(req))==0)
    else begin failures++; $display("cycle %2d: A_GNT_REQ FAIL gnt=%b past_req=%b",
                                    cyc(),gnt,$past(req)); end
  A_FAIR: assert property (req==2'b11 ##1 req==2'b11 |=> gnt!=$past(gnt))
    else begin failures++; $display("cycle %2d: A_FAIR FAIL",cyc()); end
  C_BOTH: cover property (req==2'b11 ##1 gnt[1] ##1 gnt[0])
    cov_both++;
  always_comb A_DEFER: assert final (!(gnt[0] && gnt[1]));

  task automatic random_req();
    logic [1:0] r;
    @(negedge clk);
    r=2'($urandom());
    // Holding request[0] longer than necessary is valid and avoids bad stimulus.
    if (req[0]) r[0]=1;
    req=r;
  endtask
  initial begin
    $dumpfile("wave.vcd");$dumpvars(0,tb);
    repeat(2) @(negedge clk);rst_n=1;
    $assertoff(0,tb.A_FAIR);
    repeat(10) random_req();
    $asserton(0,tb.A_FAIR);
    repeat(80) random_req();
    @(negedge clk);req=0;
    repeat(3) @(negedge clk);
    $display("SUMMARY: C_BOTH hits=%0d assertion_errors=%0d",cov_both,failures);
    $finish;
  end
endmodule
