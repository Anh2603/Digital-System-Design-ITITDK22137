#!/usr/bin/env bash
# Only clones the official third-party UVM library; it is not bundled in this ZIP.
set -euo pipefail
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
PROJECT_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$PROJECT_ROOT"
if [[ -f uvm-verilator/src/uvm_pkg.sv ]]; then
  echo '[OK] UVM library already exists.'
else
  echo '[Setup] Cloning official chipsalliance/uvm-verilator repository...'
  git clone https://github.com/chipsalliance/uvm-verilator.git
fi
printf '\nUVM is at: %s/uvm-verilator/src\n' "$PROJECT_ROOT"
printf 'Verilator: '; verilator --version || true
