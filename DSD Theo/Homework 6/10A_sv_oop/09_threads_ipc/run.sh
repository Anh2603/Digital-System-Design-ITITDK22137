#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb tb.sv ;;
 experiment) ../../scripts/vrun.sh tb tb.sv -- +define+MORE_KEYS +define+SMALL_MAILBOX ;;
 *) echo 'Use: ./run.sh [normal|experiment]'; exit 2;;
esac
