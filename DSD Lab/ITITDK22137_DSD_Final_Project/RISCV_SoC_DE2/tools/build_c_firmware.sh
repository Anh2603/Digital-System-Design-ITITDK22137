#!/usr/bin/env bash
# Rebuild the firmware from the manual's C listings with RISC-V GCC.
set -euo pipefail
cd -- "$(dirname "$0")/.."
prefix=${RISCV_PREFIX:-riscv64-unknown-elf-}
for tool in gcc objcopy objdump; do
    command -v "${prefix}$tool" >/dev/null || { echo "Missing ${prefix}$tool" >&2; exit 1; }
done
flags=(-march=rv32i -mabi=ilp32 -Os -ffreestanding -fno-builtin -fno-tree-loop-distribute-patterns -msmall-data-limit=0 -DCLK_HZ=50000000u)
mkdir -p sw/build/c fpga/de2/firmware
for program in lab06_sum lab07_gpio lab08_timer lab09_uart lab10_accel lab11_main lab13_dma; do
    for mode in sim board; do
        defs=()
        if [[ $mode == sim ]]; then
            defs=(-DSIM)
            name="${program}_sim"
        elif [[ $program == lab06_sum ]]; then
            continue
        else
            name=$program
        fi
        stem="sw/build/c/$name"
        "${prefix}gcc" "${flags[@]}" "${defs[@]}" -nostdlib -nostartfiles -Wl,-T,sw/link.ld -Wl,-e,_start -Wl,--no-relax sw/crt0.S "sw/$program.c" -lgcc -o "$stem.elf"
        "${prefix}objdump" -d "$stem.elf" > "$stem.lst"
        "${prefix}objcopy" -O binary "$stem.elf" "$stem.bin"
        python3 tools/bin2hex.py "$stem.bin" "$stem.hex"
    done
done
stem=sw/build/c/isa_test
"${prefix}gcc" "${flags[@]}" -nostdlib -nostartfiles -Wl,-T,sw/link.ld -Wl,-e,_start -Wl,--no-relax sw/isa_test.S -o "$stem.elf"
"${prefix}objdump" -d "$stem.elf" > "$stem.lst"
"${prefix}objcopy" -O binary "$stem.elf" "$stem.bin"
python3 tools/bin2hex.py "$stem.bin" "$stem.hex"
# Activate only after every application build succeeds.
for hex in sw/build/c/*.hex; do
    name=${hex##*/}
    cp "$hex" "sw/build/$name"
    if [[ $name != *_sim.hex && $name != isa_test.hex ]]; then cp "$hex" "fpga/de2/firmware/$name"; fi
done
echo 'Built and activated GCC firmware for Lab 6–11 and 13. ELF and disassembly: sw/build/c/'
