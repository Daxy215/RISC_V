#define UART_STATUS (*(volatile unsigned int *)0x800004)
#define UART_TX     (*(volatile unsigned int *)0x800000)

#define UART_BUSY (1 << 0)

void wait() {
    while (UART_STATUS & UART_BUSY);
}

void putc_(char c) { wait(); UART_TX = c; }

int main(void) {
    while (1) {
        putc_('A');
        putc_('B');
        putc_('C');
        putc_('D');
        putc_('\n');
    }
}
