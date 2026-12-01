#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv ++ +NUM=300 ;;
 small) ../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv ++ +NUM=20 ;;
 bug) ../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv -- +define+BUG ++ +NUM=300 ;;
 bug_nocorner) ../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv -- +define+BUG +define+NO_CORNER ++ +NUM=300 ;;
 *) echo 'Use: ./run.sh [normal|small|bug|bug_nocorner]'; exit 2;;
esac
