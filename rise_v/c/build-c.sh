#!/usr/bin/env bash
set -e

riscv32-unknown-elf-gcc -march=rv32i -mabi=ilp32 -mno-relax \
    -O3 -flto \
    -ffreestanding -nostdlib -nostartfiles \
    -ffunction-sections -Wl,--gc-sections \
    -T link.ld crt0.S \
    main.c \
    -o main.elf

if riscv32-unknown-elf-objdump -dr main.elf | grep -q R_RISCV; then
    echo "ERROR: unresolved relocations"
    exit 1
fi

riscv32-unknown-elf-objcopy -O binary main.elf main.bin
riscv32-unknown-elf-objdump -d main.elf

riscv32-unknown-elf-size main.elf

xxd -e -g4 -c4 main.bin | awk '{
    printf "memory[%02d] = 32'\''h%s;\n", NR-1, $2
}' > main.hex

riscv32-unknown-elf-objdump -d main.elf | head -4

echo "OK: $(wc -l < main.hex) words"

# Upload to ROM.sv
python3 - <<'PY'
import re
from pathlib import Path

rom = Path("../src/ROM.sv")
source = rom.read_text()
words = Path("main.hex").read_text().splitlines()

if not 1 <= len(words) <= 4096:
    raise SystemExit(f"Firmware has {len(words)} words. ROM holds 4096.")

block = re.search(
    r"(?m)^[ \t]*memory\[0+\][ \t]*=[^;\n]*;"
    r"(?:\n[ \t]*memory\[\d+\][ \t]*=[^;\n]*;)*",
    source,
)

if block is None:
    raise SystemExit("Couldn't find the ROM initialization block.")

firmware = "\n".join("    " + word for word in words)
rom.write_text(source[:block.start()] + firmware + source[block.end():])
PY

for arg in "$@"; do
    if [[ "$arg" == "-b" ]]; then
        ../build.sh ../rise_v.gprj
        break
    fi
done
