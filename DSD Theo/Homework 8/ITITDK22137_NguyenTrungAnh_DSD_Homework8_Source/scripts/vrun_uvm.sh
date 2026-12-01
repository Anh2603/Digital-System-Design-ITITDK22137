#!/usr/bin/env bash
# Build/run a UVM SystemVerilog example with Verilator.
# Usage: ../../scripts/vrun_uvm.sh TOP source1.sv ... -- [compile defines] [runtime plusargs]
set -euo pipefail
if [[ $# -lt 2 ]]; then
  echo 'Usage: vrun_uvm.sh TOP FILE... -- [plusargs]' >&2
  exit 2
fi
TOP=$1; shift
src_files=(); compile_flags=(); runtime_flags=(); parsing_runtime=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --) parsing_runtime=1 ;;
    +define+*|-D*) compile_flags+=("$1") ;;
    *) if [[ $parsing_runtime -eq 1 ]]; then runtime_flags+=("$1"); else src_files+=("$1"); fi ;;
  esac
  shift
done
if [[ ${#src_files[@]} -eq 0 ]]; then echo 'ERROR: No source files.' >&2; exit 2; fi
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
PROJECT_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
if [[ -z "${UVM_HOME:-}" ]]; then
  UVM_HOME="$PROJECT_ROOT/uvm-verilator/src"
fi
if [[ ! -f "$UVM_HOME/uvm_pkg.sv" ]]; then
  echo "ERROR: Missing UVM library: $UVM_HOME/uvm_pkg.sv" >&2
  echo "From the ZIP root, run: bash scripts/setup_uvm.sh" >&2
  exit 2
fi
if ! command -v verilator >/dev/null 2>&1; then
  echo 'ERROR: verilator was not found. Check PATH or install Verilator in Ubuntu.' >&2
  exit 2
fi
for dependency in g++ make; do
  if ! command -v "$dependency" >/dev/null 2>&1; then
    echo "ERROR: Missing build tool: $dependency" >&2
    exit 2
  fi
done
if ! command -v z3 >/dev/null 2>&1; then
  echo 'WARNING: z3 is missing; tests using randomize() may fail (sudo apt install z3).' >&2
fi
# UVM 2020.3.2 was first officially supported with Verilator 5.052.
# Older versions can fail inside the third-party UVM library, not the DUT.
verilator_version=$(verilator --version)
if [[ "$verilator_version" =~ Verilator[[:space:]]+([0-9]+)\.([0-9]+) ]]; then
  major=${BASH_REMATCH[1]}
  minor=${BASH_REMATCH[2]}
  if (( 10#$major < 5 || (10#$major == 5 && 10#$minor < 52) )); then
    echo "WARNING: $verilator_version is older than 5.052; UVM support may fail." >&2
    echo 'Read README.md for upgrading, or use EDA Playground with UVM.' >&2
  fi
fi
JOBS=${JOBS:-2}
M_DIR="obj_dir_${TOP}"
echo "[Build] Verilator: $(verilator --version)"
echo "[Build] UVM_HOME: $UVM_HOME"
echo "[Build] Top: $TOP | Sources: ${src_files[*]}"
verilator -Wno-fatal --binary -j "$JOBS" --timing --assert \
  -sv --top-module "$TOP" -Mdir "$M_DIR" \
  "+incdir+$UVM_HOME" +define+UVM_NO_DPI \
  "${compile_flags[@]}" "$UVM_HOME/uvm_pkg.sv" "${src_files[@]}" \
  2>&1 | tee build.log
BINARY="./$M_DIR/V$TOP"
if [[ ! -x "$BINARY" ]]; then
  echo "ERROR: Build output not found: $BINARY" >&2
  exit 1
fi
echo "[Sim] $BINARY +UVM_NO_RELNOTES ${runtime_flags[*]}"
"$BINARY" +UVM_NO_RELNOTES "${runtime_flags[@]}" 2>&1 | tee sim.log
