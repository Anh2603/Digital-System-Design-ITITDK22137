#!/usr/bin/env bash
set -euo pipefail
case "${1:-normal}" in
 normal) ../../scripts/vrun.sh tb tb.sv ;;
 nonvirtual) ../../scripts/vrun.sh tb tb.sv -- +define+NONVIRTUAL_KIND ;;
 *) echo 'Use: ./run.sh [normal|nonvirtual]'; exit 2;;
esac
