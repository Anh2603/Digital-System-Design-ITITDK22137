#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname "$0")/.."
root=$PWD
mkdir -p sim logs
for lab in 0 1 7 8 9 10 11 13; do
    printf -v name 'lab%02d_de2' "$lab"
    (
        cd "fpga/de2/$name"
        mapfile -t rtl < <(awk '/-name VERILOG_FILE / {print $4}' "$name.qsf")
        iverilog -g2012 -s tb_de2_board -P"tb_de2_board.LAB=$lab" -o "$root/sim/$name" "${rtl[@]}" "$root/tb/tb_de2_board.v"
        vvp -n "$root/sim/$name"
    ) | tee "logs/$name.log"
    grep -Fxq "PASS DE2 Lab $lab" "logs/$name.log"
done
