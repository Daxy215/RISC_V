#define UART_STATUS (*(volatile unsigned int *)0x800004)
#define UART_TX     (*(volatile unsigned int *)0x800000)
#define UART_BUSY   (1 << 0)

void wait_uart(void) {
    while (UART_STATUS & UART_BUSY);
}

void putc_(char c) {
    wait_uart();
    UART_TX = (unsigned char)c;
}

void puts_(const char *str) {
    while (*str) {
        putc_(*str++);
    }
}

int main(void) {
    while (1) {
        puts_("Hello from RV32I!\n");
    }
}
