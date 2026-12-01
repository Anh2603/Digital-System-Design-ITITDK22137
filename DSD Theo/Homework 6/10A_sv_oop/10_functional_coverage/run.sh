#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb tb.sv ;;
 weighted) ../../scripts/vrun.sh tb tb.sv -- +define+WEIGHT_CORNERS ;;
 *) echo 'Use: ./run.sh [normal|weighted]'; exit 2;;
esac
