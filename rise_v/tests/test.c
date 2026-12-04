#define UART ((volatile unsigned char *)0x10000000)

void putc_(char c) { *UART = c; }
void puts_(const char *s) { while (*s) putc_(*s++); }

int main(void) {
    puts_("Hello from RV32I\n");

    for (;;);
}
