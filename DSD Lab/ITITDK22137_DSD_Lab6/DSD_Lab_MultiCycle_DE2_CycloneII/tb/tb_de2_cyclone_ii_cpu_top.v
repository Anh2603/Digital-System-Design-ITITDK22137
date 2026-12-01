`timescale 1ns/1ps
// DE2 CPU top wrapper smoke test: requires program prog/fpga/memfile.dat.
module tb_de2_cyclone_ii_cpu_top;
  reg clk=0;
  reg [1:0] key=2'b11;
  reg [17:0] sw=0;
  wire [17:0] led;
  wire [6:0] h0,h1,h2,h3,h4,h5,h6,h7;
  integer errors=0;
  always #10 clk=~clk; // actual 50 MHz
  top_de2_cyclone_ii #(.DIV(2),.DB(2),.MEMFILE("../prog/fpga/memfile.dat")) dut
      (clk,key,sw,led,h0,h1,h2,h3,h4,h5,h6,h7);
  task check(input condition, input [8*72-1:0] msg);
    begin
      if(condition !== 1'b1) begin $display("FAIL %s",msg);errors=errors+1;end
      else $display("ok %s",msg);
    end
  endtask
  task press;
    begin key[1]=0; #250; key[1]=1; #250; end
  endtask
  initial begin
    $dumpfile("de2_cyclone_ii_cpu_top.vcd");$dumpvars(0,tb_de2_cyclone_ii_cpu_top);
    #100; key[0]=0; #250; key[0]=1; #250;
    sw[9]=0;
    repeat(4) press();
    // Debug select 3=register file, addr=2 -> R2 should be 5 after first ADDI.
    sw[7:5]=3; sw[4:0]=2; #20;
    check(h0==7'b0010010 && h1==7'b1000000,"CPU STEP: R2=0x00000005");
    check(led[3:0]==4'd0,"CPU STEP: controller returned to S0");
    // Switch to RUN; the CPU should eventually write 7 to address 84.
    sw[9]=1;
    wait(led[9] === 1'b1);
    #30;
    check(led[9]===1'b1,"CPU RUN: done LED asserted");
    sw[7:5]=4;sw[4:0]=21; #30;
    check(h0==7'b1111000 && h1==7'b1000000,"CPU RUN: Mem[84]=7");
    $display("de2_cyclone_ii_cpu_top: %0d errors -> %s",errors,errors?"FAIL":"PASS");
    $finish;
  end
  initial begin
    #1000000;
    $display("FAIL timeout: CPU done LED never asserted");
    if(errors) $fatal(1,"DE2 board smoke test failed");
    $finish;
  end
endmodule
