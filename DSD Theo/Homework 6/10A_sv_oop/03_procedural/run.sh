#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb counter.sv tb.sv ;;
 w3) ../../scripts/vrun.sh tb counter.sv tb.sv -- +define+W3 ;;
 *) echo 'Use: ./run.sh [normal|w3]'; exit 2;;
esac
