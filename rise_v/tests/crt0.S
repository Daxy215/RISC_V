.section .text.init
.globl _start

_start:
    la sp, _stack_top        # Load stack top address into sp

    # Copy .data from ROM to RAM
    la t0, __data_load_start # Load source address from ROM
    la t1, __data_start      # Load destination address in RAM
    la t2, __data_end        # Load end address of .data

1:
    bgeu t1, t2, 2f          # If (t1 >= t2) jump to label 2
    lw t3, 0(t0)             # Load 4 bytes from ROM into t3
    sw t3, 0(t1)             # Store 4 bytes into RAM
    addi t0, t0, 4           # Add 4 bytes to source address
    addi t1, t1, 4           # Add 4 bytes to destination address
    j 1b                     # Jump back to start of loop

2:
    # Clear .bss
    la t0, __bss_start       # Load start address of .bss
    la t1, __bss_end         # Load end address of .bss

3:
    bgeu t0, t1, 4f          # If (t0 >= t1) jump to label 4
    sw zero, 0(t0)           # Reset the value written at t0
    addi t0, t0, 4           # Add 4 bytes to t0
    j 3b                     # Jump back to start of loop

4:
    call main                # Call the main function

5:
    j 5b                     # Jump back to label 5 (infinite loop)
