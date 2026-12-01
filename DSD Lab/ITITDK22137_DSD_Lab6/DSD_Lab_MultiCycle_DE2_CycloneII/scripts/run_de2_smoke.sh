#!/bin/sh
# Run from anywhere. Requires iverilog + vvp on Linux or WSL.
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT/sim"
for name in lab cpu; do
  case "$name" in
    lab) tb=tb_de2_cyclone_ii_lab_top;;
    cpu) tb=tb_de2_cyclone_ii_cpu_top;;
  esac
  echo "===== Running $tb ====="
  iverilog -g2012 -s "$tb" -I ../tb -o "$tb.vvp" "../tb/$tb.v" ../src/*.v ../fpga/*.v
  vvp -n "$tb.vvp"
done
