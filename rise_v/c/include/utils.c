typedef unsigned char u8;
typedef          char s8;

typedef unsigned short u16;
typedef          short s16;

typedef unsigned int u32;
typedef          int s32;

# define UINT8_MAX		(255)
# define UINT16_MAX		(65535)
# define UINT32_MAX		(4294967295U)

// Taken from https://www.firmcodes.com/write-printf-function-c/
/*char *convert(u32 num, int base) {
    static char representation[]= "0123456789ABCDEF";
    static char buffer[50];
    char *ptr = &buffer[49];

    *ptr = '\0';

    do {
        *--ptr = representation[num%base];
        num /= base;
    } while(num != 0);

    return ptr;
}*/

// I don't... have division
/*char *convert(u32 num, int base) {
    static const char representation[] = "0123456789ABCDEF";
    static char buffer[50];
    char *ptr = &buffer[49];
    *ptr = '\0';

    if (base > 1 && (base & (base - 1)) == 0) {
        unsigned shift = 0;
        while ((1u << shift) < (unsigned)base) shift++;
        u32 mask = (u32)base - 1;

        do {
            *--ptr = representation[num & mask];
            num >>= shift;
        } while (num);
    } else {
        u32 powers[33];
        int top = 0;
        powers[0] = 1;

        while (powers[top] <= UINT32_MAX / (u32)base) {
            powers[top + 1] = powers[top] * (u32)base;
            top++;
        }

        for (int k = top; k >= 0; --k) {
            unsigned d = 0;

            while (num >= powers[k]) {
                num -= powers[k];
                d++;
            }

            if (d || ptr != &buffer[49] || k == 0)
                *--ptr = representation[d];
        }
    }

    return ptr;
}*/

// Then I realise.. I don't have multiply.. either...
char *convert(u32 num, int base) {
    static const char rep[] = "0123456789ABCDEF";

    char buffer[50];
    char *ptr = &buffer[49];
    *ptr = '\0';

    if (base > 1 && (base & (base - 1)) == 0) {
        unsigned shift = 0;

        while ((1u << shift) < (unsigned)base) shift++;

        u32 mask = (u32)base - 1;

        do { *--ptr = rep[num & mask]; num >>= shift; } while (num);

        return ptr;
    }

    u32 powers[33];
    int top = 0;
    powers[0] = 1;

    for (;;) {
        u32 next = 0, add = powers[top];
        int overflow = 0;

        for (int i = 0; i < base; i++) {  /* next = powers[top] * base */
            u32 t = next + add;
            if (t < next) { overflow = 1; break; }  /* wrapped */
            next = t;
        }

        if (overflow) break;
        powers[++top] = next;
    }

    int started = 0;
    for (int k = top; k >= 0; --k) {
        unsigned d = 0;

        while (num >= powers[k]) { num -= powers[k]; d++; }

        if (d || started || k == 0) { *--ptr = rep[d]; started = 1; }
    }

    return ptr;
}
