#!/usr/bin/env bash
# Baseline-only examples, with fail-fast behavior.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
for dir in \
  01_data_types 01b_four_state_x 02_arrays_queues 03_procedural \
  04_interface_clocking 05_class_basics 06_inheritance_polymorphism \
  07_static_param_classes 08_randomization 09_threads_ipc \
  10_functional_coverage 11_layered_tb_alu 12_layered_tb_fifo; do
  echo ""
  echo "===== RUNNING $dir ====="
  (cd "$root/$dir" && bash ./run.sh)
done
echo 'Baseline examples all finished (review individual TEST PASSED/error logs before submitting).'
