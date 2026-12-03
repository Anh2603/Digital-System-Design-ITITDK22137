#!/usr/bin/env bash
# Run exact FPGA hierarchy simulation and a focused store-forwarding regression.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p sim Report_Evidence/Ex13
if ! command -v iverilog >/dev/null 2>&1 || ! command -v vvp >/dev/null 2>&1; then
  echo 'ERROR: Icarus Verilog (iverilog/vvp) is required.' >&2
  exit 1
fi
S=(src/flopr.v src/flopenr.v src/floprc.v src/flopenrc.v
   src/mux2.v src/mux3.v src/adder.v src/sl2.v src/signext.v
   src/eqcmp.v src/alu.v src/maindec.v src/aludec.v src/imem.v)
B=(fpga/cpu_board.v fpga/mips_dbg.v fpga/datapath_dbg.v
   fpga/regfile_dbg.v fpga/dmem_dbg.v fpga/debounce.v)
echo '===== EX13 standard board-wrapper regression ====='
bash run_lab.sh 13 2>&1 | tee Report_Evidence/Ex13/E13_1_terminal_fixed.log
if ! grep -q 'PASS tb_cpu_board' Report_Evidence/Ex13/E13_1_terminal_fixed.log; then
  echo 'FAIL: Standard board-wrapper simulation did not PASS.' >&2
  exit 1
fi
echo '===== EX13 directed store-data regression ====='
iverilog -g2005 -s tb_ex13_store_check -o sim/e13_store_check \
  tb/tb_ex13_store_check.v "${B[@]}" "${S[@]}" src/controller.v src/hazard.v
vvp -n sim/e13_store_check 2>&1 | tee Report_Evidence/Ex13/E13_store_regression.log
if ! grep -q 'PASS tb_ex13_store_check' Report_Evidence/Ex13/E13_store_regression.log; then
  echo 'FAIL: Store-data directed check did not PASS.' >&2
  exit 1
fi
echo 'PASS: Both EX13 RTL simulations completed.'
