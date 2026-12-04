#!/usr/bin/env bash
set -e
riscv32-unknown-elf-gcc -march=rv32i -mabi=ilp32 -mno-relax \
  -ffreestanding -nostdlib -nostartfiles \
  -T link.ld crt0.S test.c -o test.elf

if riscv32-unknown-elf-objdump -dr test.elf | grep -q R_RISCV; then
  echo "ERROR: unresolved relocations"; exit 1
fi

riscv32-unknown-elf-objcopy -O binary test.elf test.bin
xxd -e -g4 -c4 test.bin | awk '{print $2}' > test.hex

riscv32-unknown-elf-objdump -dr test.elf | grep -c R_RISCV # must be 0
riscv32-unknown-elf-objdump -d test.elf | head -4

echo "OK: $(wc -l < test.hex) words"
