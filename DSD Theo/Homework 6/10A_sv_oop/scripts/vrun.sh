#!/usr/bin/env bash
# Verilator runner for Homework 6 / 10A_sv_oop.
# Usage: ../../scripts/vrun.sh TOP FILE... [-- COMPILER_OPTIONS...] [++ RUNTIME_OPTIONS...]
# Example: ../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv -- +define+BUG ++ +NUM=300
set -euo pipefail
if (($# < 2)); then
  echo "Usage: $0 TOP FILE... [-- COMPILER_OPTIONS...] [++ RUNTIME_OPTIONS...]" >&2
  exit 2
fi
TOP=$1; shift
files=(); compiler_opts=(); runtime_opts=(); group=files
for arg in "$@"; do
  case "$arg" in
    --) group=compiler ;;
    ++) group=runtime ;;
    *) case "$group" in
      files) files+=("$arg") ;;
      compiler) compiler_opts+=("$arg") ;;
      runtime) runtime_opts+=("$arg") ;;
      esac ;;
  esac
done
if ((${#files[@]} == 0)); then echo "No SystemVerilog files supplied" >&2; exit 2; fi
V=${VERILATOR:-verilator}
if ! command -v "$V" >/dev/null 2>&1; then
  echo "ERROR: Verilator is not installed or not on PATH. Read README.md (WSL Ubuntu setup)." >&2
  exit 127
fi
command -v make >/dev/null || { echo "ERROR: make is missing" >&2; exit 127; }
command -v g++ >/dev/null || { echo "ERROR: g++ is missing" >&2; exit 127; }
opts=(--binary --timing --coverage-user -Wno-fatal -j 2 --top-module "$TOP" --Mdir "obj_dir_${TOP}")
if [[ ${HW6_TRACE:-0} == 1 ]]; then opts+=(--trace-vcd); fi
echo "================================================================="
echo "HW6 example: $(basename "$PWD"), top: $TOP"
echo "User: $(whoami) | Date: $(date '+%Y-%m-%d %H:%M:%S %Z')"
echo "================================================================="
printf 'Compile: %q ' "$V" "${opts[@]}" "${compiler_opts[@]}" "${files[@]}"; echo
if ! "$V" "${opts[@]}" "${compiler_opts[@]}" "${files[@]}" > "build_${TOP}.log" 2>&1; then
  echo "COMPILE FAILED; last 80 lines of build_${TOP}.log:"
  tail -80 "build_${TOP}.log"
  exit 1
fi
printf 'Run: ./obj_dir_%s/V%s ' "$TOP" "$TOP"
printf '%q ' "${runtime_opts[@]}"; echo
set -o pipefail
"./obj_dir_${TOP}/V${TOP}" "${runtime_opts[@]}" | tee sim.log
