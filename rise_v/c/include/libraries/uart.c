#ifndef UART
#define UART

#include <stdarg.h>

#include "../constants.c"
#include "../utils.c"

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

// Taken from https://www.firmcodes.com/write-printf-function-c/
int printf(const char *format, ...) {
    char *traverse, *s;
    u32 i = 0;

    //Module 1: Initializing Myprintf's arguments
    va_list arg;
    va_start(arg, format);

    for(traverse = format; *traverse != '\0'; traverse++) {
        // If normal character, print it
        // Must check for '\0' so we don't run off the end of the string
        while(*traverse != '%' && *traverse != '\0') {
            putc_(*traverse);
            traverse++;
        }

        // If we hit the end of the string, stop.
        if (*traverse == '\0') {
            break;
        }

        // Skip % symbol
        traverse++;

        switch(*traverse) {
            case 'c': {
                // Fetch character argument
                i = va_arg(arg, int);

                putc_((char)i);

                break;
            }

            case 'd': {
                // Fetch Decimal/Integer argument
                int d = va_arg(arg, int);

                if (d < 0) {
                    putc_('-');
                    d = -d; // negation
                }

                puts_(convert((u32)d, 10));

                break;
            }

            case 'o': {
                //Fetch Octal representation
                i = va_arg(arg, u32);

                puts_(convert(i, 8));

                break;
            }

            case 's': {
                // Fetch string
                s = va_arg(arg, char *);

                puts_(s);

                break;
            }

            case 'x': {
                // Fetch Hexadecimal representation
                i = va_arg(arg, unsigned int);

                puts_(convert(i, 16));

                break;
            }

            case '%': {
                // Literal percent sign
                putc_('%');

                break;
            }
        }
    }

    //Module 3: Closing argument list to necessary cleanup
    va_end(arg);
}

#endif // UART
