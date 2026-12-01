`timescale 1ns/1ps
// DE2 wrapper smoke test, independent of Quartus pin assignment (checked by Python).
module tb_de2_cyclone_ii_lab_top;
  reg clk=0;
  reg [1:0] key=2'b11;
  reg [17:0] sw=0;
  wire [17:0] led0,led1,led2,led9;
  wire [6:0] h00,h01,h02,h03,h04,h05,h06,h07;
  wire [6:0] h10,h11,h12,h13,h14,h15,h16,h17;
  wire [6:0] h20,h21,h22,h23,h24,h25,h26,h27;
  wire [6:0] h90,h91,h92,h93,h94,h95,h96,h97;
  integer errors=0;
  always #10 clk=~clk; // 50 MHz, matches the actual DE2 oscillator
  top_de2_cyclone_ii_lab #(.LAB(0),.DB(2)) d0
    (clk,key,sw,led0,h00,h01,h02,h03,h04,h05,h06,h07);
  top_de2_cyclone_ii_lab #(.LAB(1),.DB(2)) d1
    (clk,key,sw,led1,h10,h11,h12,h13,h14,h15,h16,h17);
  top_de2_cyclone_ii_lab #(.LAB(2),.DB(2)) d2
    (clk,key,sw,led2,h20,h21,h22,h23,h24,h25,h26,h27);
  top_de2_cyclone_ii_lab #(.LAB(9),.DB(2)) d9
    (clk,key,sw,led9,h90,h91,h92,h93,h94,h95,h96,h97);
  task check(input condition, input [8*68-1:0] desc);
    begin
      if (condition !== 1'b1) begin $display("FAIL %s",desc); errors=errors+1; end
      else $display("ok %s",desc);
    end
  endtask
  task step_btn;
    begin key[1]=0; #250; key[1]=1; #250; end
  endtask
  initial begin
    $dumpfile("de2_cyclone_ii_lab_top.vcd"); $dumpvars(0,tb_de2_cyclone_ii_lab_top);
    sw=18'h002a5; #5;
    check(led0==18'h002a5,"LAB0 LEDs reproduce SW[9:0]");
    check(h03==7'b1000000 && h02==7'b0100100 && h01==7'b0001000 && h00==7'b0010010,"LAB0 HEX3..HEX0 show 02A5, active low");
    check(h04==7'b1111111 && h07==7'b1111111,"LAB0 HEX4..HEX7 are off");
    sw=18'b00_00000010_11100100; #5;  // SW9:8 = 10, d3..d0 = 11 10 01 00
    check(led1[1:0]==2'd2 && h10==7'b0100100,"LAB1 mux4: s=10 yields 2");
    // LAB2: reset, load 0x56, verify hold and load 0xFF.
    sw=18'h00156; key[0]=0; #250; key[0]=1; #250;
    step_btn(); #10;
    check(led2[7:0]==8'h56 && h20==7'b0000010 && h21==7'b0010010,"LAB2 load enabled 0x56");
    sw=18'h000ff; #20; step_btn(); #10;
    check(led2[7:0]==8'h56,"LAB2 enable low holds 0x56");
    sw=18'h001ff; #20; step_btn(); #10;
    check(led2[7:0]==8'hff,"LAB2 re-enabled captures 0xFF");
    // Lab9 FSM: reset S0 -> S1 -> S9 -> S10 -> S0 for ADDI op.
    key[0]=0; #250; key[0]=1; #250;
    sw=18'h00008; #20;
    check(led9[3:0]==4'd0,"LAB9 reset at S0");
    step_btn(); #10; check(led9[3:0]==4'd1,"LAB9 fetch -> S1");
    step_btn(); #10; check(led9[3:0]==4'd9,"LAB9 ADDI -> S9");
    step_btn(); #10; check(led9[3:0]==4'd10,"LAB9 S10");
    step_btn(); #10; check(led9[3:0]==4'd0,"LAB9 return S0");
    $display("de2_cyclone_ii_lab_top: %0d errors -> %s",errors,errors?"FAIL":"PASS");
    if(errors) $fatal(1,"DE2 board smoke test failed");
    $finish;
  end
endmodule
