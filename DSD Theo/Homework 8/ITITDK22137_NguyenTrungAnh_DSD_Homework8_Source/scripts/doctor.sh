#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$ROOT"
echo "HW8 source root: $ROOT"
case "$ROOT" in
  /mnt/*) echo 'NOTE: Working directly on a Windows drive may be slow or lose +x permissions.'
          echo 'Recommended: copy this directory into ~/HW8 on Ubuntu/WSL.' ;;
esac
missing=0
for tool in bash git verilator g++ make z3; do
  if command -v "$tool" >/dev/null 2>&1; then
    echo "[OK] $tool: $(command -v "$tool")"
  else
    echo "[MISSING] $tool"
    missing=1
  fi
done
if command -v verilator >/dev/null 2>&1; then
  ver=$(verilator --version)
  echo "Version: $ver"
  if [[ "$ver" =~ Verilator[[:space:]]+([0-9]+)\.([0-9]+) ]]; then
    maj=${BASH_REMATCH[1]}; min=${BASH_REMATCH[2]}
    if (( 10#$maj < 5 || (10#$maj == 5 && 10#$min < 52) )); then
      echo '[WARNING] For UVM 2020.3.2, Verilator >=5.052 is recommended.'
    fi
  fi
fi
UVM_DIR="${UVM_HOME:-$ROOT/uvm-verilator/src}"
if [[ -f "$UVM_DIR/uvm_pkg.sv" ]]; then
  echo "[OK] UVM package: $UVM_DIR/uvm_pkg.sv"
else
  echo "[MISSING] UVM package: $UVM_DIR/uvm_pkg.sv"
  echo 'Next step: bash scripts/setup_uvm.sh'
fi
for shfile in "$ROOT"/scripts/*.sh "$ROOT"/10C_uvm/*/run.sh; do
  if [[ -x "$shfile" ]]; then :; else echo "[PERMISSIONS] Not executable: $shfile"; fi
done
if (( missing )); then
  echo 'Install the missing Ubuntu dependencies, then rerun this check.'
  exit 1
fi
