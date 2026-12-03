DSD Lab - Pipelined MIPS Processor on an FPGA Kit : code pack
==============================================================
Companion code of the lab manual "Design of a Pipelined MIPS Processor on an FPGA Kit"
(Lecture 13, Harris & Harris Section 7.5).

Requirements: Icarus Verilog (iverilog, vvp), Python 3, GTKWave (waveforms).
Optional: Verilator (Lab 12 lint), Vivado (Basys 3) or Quartus Prime Lite (DE10-Lite).

Run from this folder:
  ./run_lab.sh 1      Lab 1  pipeline registers
  ./run_lab.sh 2      Lab 2  mux2, mux3, adder, sl2, signext, eqcmp
  ./run_lab.sh 3      Lab 3  ALU, register file
  ./run_lab.sh 4      Lab 4  main decoder, ALU decoder, pipelined controller
  ./run_lab.sh 5..7   Labs 5-7  Fetch / + Decode / + Execute (steps/lab05..07)
  ./run_lab.sh 8..10  Labs 8-10 + Memory/Writeback / + forwarding / + load-use stall
  ./run_lab.sh 11     Lab 11 complete processor (src/), all test programs
  ./run_lab.sh 12     Lab 12 fault injection and lint
  ./run_lab.sh 13     Lab 13 simulation of the FPGA board wrapper
  ./run_lab.sh all    everything; reference outputs are in logs/

Folders
  src/    final design             steps/  intermediate designs of Labs 5-10
  tb/     testbenches              prog/   mipsgold.py, stage_expect.py, test programs
  fpga/   board files (lab_demos.v for Labs 0-4, cpu_board.v + debug CPU for Lab 13,
          top_de10lite*.v / de10lite.qsf / de10lite.sdc, top_basys3*.v / basys3.xdc)
  sim/    simulation outputs (created by run_lab.sh)
  logs/   reference outputs printed in the manual

Assemble and check your own program:
  python3 prog/mipsgold.py prog/myprog.asm sim/myprog
  iverilog -g2005 -DLAB11 -o sim/sys tb/tb_lab.v src/*.v && vvp -n sim/sys +dir=sim/myprog +trace
