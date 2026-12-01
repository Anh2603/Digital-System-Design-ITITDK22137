#!/usr/bin/env bash
set -euo pipefail
# Normal E01: ./run.sh ; E01-X: ./run.sh swap
case "${1:-normal}" in
  normal) ../scripts/vrun.sh tb tb.sv ;;
  swap)   ../scripts/vrun.sh tb tb.sv -- +define+SWAP_STRUCT ;;
  *) echo 'Use: ./run.sh [normal|swap]' >&2; exit 2 ;;
esac
