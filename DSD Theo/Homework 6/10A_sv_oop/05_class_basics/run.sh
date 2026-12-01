#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb tb.sv ;;
 shallow) ../../scripts/vrun.sh tb tb.sv -- +define+SHALLOW_EXPERIMENT ;;
 *) echo 'Use: ./run.sh [normal|shallow]'; exit 2;;
esac
