#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb add_if.sv adder.sv tb.sv ;;
 modport) ../../scripts/vrun.sh tb add_if.sv adder_modport.sv tb.sv -- +define+USE_MODPORT ;;
 skew0) ../../scripts/vrun.sh tb add_if.sv adder.sv tb.sv -- +define+NO_OUTPUT_SKEW ;;
 early) ../../scripts/vrun.sh tb add_if.sv adder.sv tb.sv -- +define+EARLY_CHECK ;;
 skew0_early) ../../scripts/vrun.sh tb add_if.sv adder.sv tb.sv -- +define+NO_OUTPUT_SKEW +define+EARLY_CHECK ;;
 *) echo 'Use: ./run.sh [normal|modport|skew0|early|skew0_early]'; exit 2;;
esac
