#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
bash ../../scripts/vrun_uvm.sh tb tb.sv -- +UVM_TESTNAME=normal_test
