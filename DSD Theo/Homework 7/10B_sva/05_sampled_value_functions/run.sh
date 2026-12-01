#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"
../scripts/vrun.sh tb fsm.sv tb.sv
