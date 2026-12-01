#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb_top fifo_if.sv fifo_pkg.sv fifo.sv tb_top.sv ;;
 bug_count) ../../scripts/vrun.sh tb_top fifo_if.sv fifo_pkg.sv fifo.sv tb_top.sv -- +define+BUG_COUNT ;;
 bug_full) ../../scripts/vrun.sh tb_top fifo_if.sv fifo_pkg.sv fifo.sv tb_top.sv -- +define+BUG_FULL ;;
 *) echo 'Use: ./run.sh [normal|bug_count|bug_full]'; exit 2;;
esac
