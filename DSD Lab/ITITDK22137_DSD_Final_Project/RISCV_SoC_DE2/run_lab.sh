#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname "$0")"
mkdir -p sim logs
run() {
    local test="$1" output="$2" expected="$3"; shift 3
    iverilog -g2012 "-DWAVE_FILE=\"sim/$output.vcd\"" -s "$test" -o "sim/$output" "$@" "tb/$test.v" src/*.v steps/*.v fpga/lab_demos.v tb/uart_monitor.v
    vvp -n "sim/$output" | tee "logs/$output.log"
    grep -Fxq "PASS $expected" "logs/$output.log"
}
lab() {
    echo "=== LAB $1 ==="
    case "$1" in
    0) run tb_lab0 tb_lab0 tb_lab0;;
    1) run tb_alu tb_alu tb_alu; run tb_brcmp tb_brcmp tb_brcmp; run tb_lab1_demo tb_lab1_demo tb_lab1_demo fpga/de2/de2_top_core.v;;
    2) run tb_regfile tb_regfile tb_regfile; run tb_imm_gen tb_imm_gen tb_imm_gen;;
    3) run tb_lsu tb_lsu tb_lsu; run tb_ram tb_ram tb_ram;;
    4) run tb_control tb_control tb_control;;
    5) run tb_core tb_core tb_core; run tb_core tb_core_wait tb_core -Ptb_core.MAXWAIT=3;;
    6) run tb_l6 tb_l6 tb_l6;;
    7) run tb_l7 tb_l7 tb_l7;;
    8) run tb_timer tb_timer tb_timer; run tb_l8 tb_l8 tb_l8;;
    9) run tb_uart tb_uart tb_uart; run tb_l9 tb_l9 tb_l9;;
    10) run tb_popcount tb_popcount tb_popcount; run tb_soc tb_l10 tb_soc '-DHEX="sw/build/lab10_accel_sim.hex"';;
    11) run tb_soc tb_soc tb_soc; run tb_soc tb_soc_isa tb_soc '-DHEX="sw/build/isa_test.hex"';;
    12) run tb_apb tb_apb tb_apb; run tb_axil tb_axil tb_axil;;
    13) run tb_dma tb_dma tb_dma; run tb_arbiter tb_arbiter tb_arbiter; run tb_l13 tb_l13 tb_l13;;
    *) echo 'Usage: ./run_lab.sh 0..13 | all' >&2; return 2;;
    esac
}
if [[ ${1:-all} == all ]]; then for i in {0..13}; do lab "$i"; done; else lab "$1"; fi
