#!/usr/bin/env bash
set -euo pipefail
# ./run.sh [seed] ; e.g. ./run.sh 1, ./run.sh 2, ./run.sh 3
if [[ $# -eq 0 ]]; then ../../scripts/vrun.sh tb tb.sv;
else ../../scripts/vrun.sh tb tb.sv ++ "+verilator+seed+$1"; fi
