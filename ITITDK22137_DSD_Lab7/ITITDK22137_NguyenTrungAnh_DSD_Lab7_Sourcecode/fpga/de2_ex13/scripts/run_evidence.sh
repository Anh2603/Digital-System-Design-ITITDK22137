#!/usr/bin/env bash
# Save actual output of an original Lab 7 script while still displaying it.
# Use from WSL Ubuntu: bash scripts/run_evidence.sh <1..13|all>
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
exercise="${1:-}"
case "$exercise" in
  all) file="Report_Evidence/all_terminal.log" ;;
  [1-9]|1[0-3]) printf -v d '%02d' "$exercise"; file="Report_Evidence/Ex${d}/E${d}_terminal.log" ;;
  *) echo 'Usage: bash scripts/run_evidence.sh <1..13|all>' >&2; exit 2 ;;
esac
mkdir -p "$(dirname "$file")"
echo "Writing $file; screenshots must be captured manually (Win+Shift+S)."
bash run_lab.sh "$exercise" 2>&1 | tee "$file"
