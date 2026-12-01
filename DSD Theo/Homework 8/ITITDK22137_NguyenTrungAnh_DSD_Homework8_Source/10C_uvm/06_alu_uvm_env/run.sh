#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash ../../scripts/vrun_uvm.sh tb_top alu_if.sv alu.sv alu_pkg.sv tb_top.sv -- +UVM_TESTNAME=alu_full_test
