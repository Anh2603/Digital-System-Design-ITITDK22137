#!/usr/bin/env bash
set -euo pipefail
case "${1:-icarus}" in
  icarus) ../../scripts/irun.sh ;;
  verilator) ../../scripts/vrun.sh tb tb.sv ;;
  *) echo 'Use: ./run.sh [icarus|verilator]' >&2; exit 2 ;;
esac
