#define UART ((volatile unsigned char *)0xC00004)

void putc_(char c) { *UART = c; }
void puts_(const char *s) { while (*s) putc_(*s++); }

int main(void) {
    puts_("Hello world!!\n");

    for (;;);
}
