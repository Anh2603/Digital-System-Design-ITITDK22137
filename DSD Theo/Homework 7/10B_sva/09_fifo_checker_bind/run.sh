#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
../scripts/vrun.sh tb fifo.sv fifo_sva.sv tb.sv
