#!/usr/bin/env bash
set -e

riscv32-unknown-elf-gcc -march=rv32i -mabi=ilp32 -mno-relax \
    -ffreestanding -nostdlib -nostartfiles \
    -T link.ld crt0.S \
    main.c $(find libraries -name '*.c') \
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
