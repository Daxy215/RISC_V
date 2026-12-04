.section .text.init
.globl _start

_start:
    la sp, _stack_top

    la t0, __bss_start
    la t1, __bss_end

# Loop through the variables
1:
    bgeu t0, t1, 2f     # if (t0 >= t1) jump to main
    sw zero, 0(t0)      # Reset the value written at t0
    addi t0, t0, 4      # Add 4 bytes to t0
    j 1b                # Jump back to start of function

2:
    call main           # Jump into main

3:
    j 3b                # Infinite loop
