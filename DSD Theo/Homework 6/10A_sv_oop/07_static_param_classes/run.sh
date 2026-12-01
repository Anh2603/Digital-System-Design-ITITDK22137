#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb tb.sv ;;
 private) ../../scripts/vrun.sh tb tb.sv -- +define+ACCESS_PRIVATE ;;
 *) echo 'Use: ./run.sh [normal|private]'; exit 2;;
esac
