#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
../scripts/vrun.sh tb pipe.sv tb.sv
