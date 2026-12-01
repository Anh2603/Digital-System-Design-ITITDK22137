#!/usr/bin/env bash
set -euo pipefail
command -v iverilog >/dev/null || { echo 'ERROR: Install Icarus Verilog (iverilog/vvp).'; exit 127; }
echo "User: $(whoami) | Date: $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo 'Compile: iverilog -g2012 -s tb -o sim.vvp tb.sv'
iverilog -g2012 -s tb -o sim.vvp tb.sv
echo 'Run: vvp -n sim.vvp'
vvp -n sim.vvp | tee sim.log
