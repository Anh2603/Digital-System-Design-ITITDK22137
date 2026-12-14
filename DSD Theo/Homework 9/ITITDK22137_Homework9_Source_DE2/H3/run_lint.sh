#!/usr/bin/env bash
set -u
set -o pipefail

here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
output_dir="${1:-"$here/lint_logs"}"
mkdir -p -- "$output_dir" || exit 1
verilator --version | tee "$output_dir/version.log" || exit 1

result=0
for source in C3/bcd_ge5 D6/mux8_case D6/mux8_tree D7/comparator4 \
              E4/counter60 F2/moore1010 F2/mealy1010 F4/traffic_min3; do
    module="${source##*/}"
    log="$output_dir/$module.log"
    verilator --lint-only -Wall --top-module "$module" "$here/../$source.v" \
        2>&1 | tee "$log"
    status=("${PIPESTATUS[@]}")
    printf '%s: Verilator exit=%s\n' "$module" "${status[0]}" | tee -a "$log" || exit 1
    if (( status[0] != 0 || status[1] != 0 )); then
        result=1
    fi
done
exit "$result"
