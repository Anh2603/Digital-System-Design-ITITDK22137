#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
../scripts/vrun.sh tb designs.sv tb.sv
