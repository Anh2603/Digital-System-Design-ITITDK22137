#!/usr/bin/env bash
# Generic Verilator 5.x runner. Example:
# ../../scripts/vrun.sh tb designs.sv tb.sv -- +define+BUG
# ../../scripts/vrun.sh tb tb.sv ++ +BAD
set -Eeuo pipefail
if ! command -v verilator >/dev/null 2>&1; then
  echo 'ERROR: Verilator not found. Try: verilator --version' >&2
  exit 127
fi
if (( $# < 2 )); then
  echo 'Usage: vrun.sh <top> <source.sv> ... [-- +define+BUG] [++ +PLUSARG]' >&2
  exit 2
fi
TOP="$1"; shift
phase=files
src=(); defines=(); plusargs=()
for arg in "$@"; do
  case "$arg" in
    --) phase=defines ;;
    ++) phase=plusargs ;;
    *) case "$phase" in
         files) src+=("$arg") ;;
         defines) defines+=("$arg") ;;
         plusargs) plusargs+=("$arg") ;;
       esac ;;
  esac
done
if (( ${#src[@]} == 0 )); then echo 'ERROR: No source files.' >&2; exit 2; fi
mkdir -p obj_dir
printf '[COMPILER] Verilator: %s\n' "$(verilator --version)"
printf '[COMPILER] Top=%s; sources=%s; defines=%s\n' "$TOP" "${src[*]}" "${defines[*]:-none}"
printf '[COMPILER] Building (full output in compile.log)...\n'
# -Wno-fatal makes ordinary warnings non-fatal, not failing assertions.
if ! verilator --binary --timing --assert --coverage-user --trace -Wno-fatal \
      -j 2 --top-module "$TOP" --Mdir obj_dir \
      "${src[@]}" "${defines[@]}" > compile.log 2>&1; then
  echo '[COMPILER] FAILED. Last 70 lines of compile.log:'
  tail -n 70 compile.log
  exit 1
fi
bin="./obj_dir/V${TOP}"
if [[ ! -x "$bin" ]]; then echo "ERROR: binary $bin missing"; exit 1; fi
cmd=("$bin" "${plusargs[@]}")
printf '[SIM] %s\n' "${cmd[*]}"
set +e
{ printf '[COMMAND] %s\n' "$bin ${plusargs[*]:-}"; "${cmd[@]}"; } 2>&1 | tee sim.log
result=${PIPESTATUS[0]}
set -e
printf '[SIM] Exit code: %s; evidence saved in %s/sim.log\n' "$result" "$PWD"
if (( result != 0 )); then
  echo '[SIM] Nonzero exit: a $fatal/$error or simulator assertion may have halted this bug run.'
fi
exit "$result"
