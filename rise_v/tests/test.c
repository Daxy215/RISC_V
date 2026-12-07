typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;

#define GPU_BASE       0x00001000
#define GPU_RAM        ((volatile u32 *)GPU_BASE)

#define GPU_COMMAND    (*(volatile u32 *)0x800008)
#define GPU_STATUS     (*(volatile u32 *)0x80000C)

#define GPU_BUSY       (1u << 0)

// Opcodes.
#define DRAW_PIXEL      0
#define DRAW_LINE       1
#define FILL_RECTANGLE  2
#define FILL_TRIANGLE   3

// Header bit positions (matching SystemVerilog packed structs).
#define GPU_OPCODE(v)       (((u32)(v) & 0x7)    << 0)
#define GPU_X(v)             (((u32)(v) & 0x7FF)  << 3)
#define GPU_Y(v)             (((u32)(v) & 0x3FF)  << 14)
#define GPU_TEXTURED        (1u << 24)
#define GPU_MULTICOLOR      (1u << 25)
#define GPU_ALPHA_BLENDING  (1u << 26)
#define GPU_DOT_SIZE(v)     (((u32)(v) & 0x1F)   << 27)

// Additional word encoders.
#define GPU_LINE_X2(v)        (((u32)(v) & 0x7FF) << 0)
#define GPU_LINE_Y2(v)        (((u32)(v) & 0x3FF) << 11)
#define GPU_LINE_THICKNESS(v) (((u32)(v) & 0xF)   << 21)

#define GPU_VERTEX_X(v)      (((u32)(v) & 0x7FF) << 0)
#define GPU_VERTEX_Y(v)      (((u32)(v) & 0x3FF) << 11)

#define GPU_RECT_WIDTH(v)   (((u32)(v) & 0x7FF) << 0)
#define GPU_RECT_HEIGHT(v)  (((u32)(v) & 0x3FF) << 11)

#define GPU_COLOR_RED(v)    (((u32)(v) & 0xFF) << 24)
#define GPU_COLOR_GREEN(v)  (((u32)(v) & 0xFF) << 16)
#define GPU_COLOR_BLUE(v)   (((u32)(v) & 0xFF) << 8)
#define GPU_COLOR_ALPHA(v)  (((u32)(v) & 0xFF) << 0)

#define GPU_UV_U(v)         (((u32)(v) & 0xFFFF) << 0)
#define GPU_UV_V(v)         (((u32)(v) & 0xFFFF) << 16)

#define GPU_TEXTURE_WIDTH(v)  (((u32)(v) & 0xFFFF) << 0)
#define GPU_TEXTURE_HEIGHT(v) (((u32)(v) & 0xFFFF) << 16)

// Command buffer writer.
static u32 gpu_offset;

static void gpu_reset_buffer(void) {
    gpu_offset = 0;
}

static void gpu_write_word(u32 word) {
    GPU_RAM[gpu_offset++] = word;
}

// DRAW_PIXEL.
static void gpu_draw_pixel(u32 x, u32 y, u32 dot_size) {
    gpu_write_word(GPU_DOT_SIZE(dot_size) | GPU_X(x) | GPU_Y(y) | GPU_OPCODE(DRAW_PIXEL));
}

// DRAW_LINE.
static void gpu_draw_line(u32 x1, u32 y1, u32 x2, u32 y2, u32 thickness) {
    gpu_write_word(GPU_X(x1) | GPU_Y(y1) | GPU_OPCODE(DRAW_LINE));

    gpu_write_word(GPU_LINE_X2(x2) | GPU_LINE_Y2(y2) | GPU_LINE_THICKNESS(thickness));
}

// DRAW_RECTANGLE.
static void gpu_draw_rectangle(u32 x, u32 y, u32 width, u32 height) {
    gpu_write_word(GPU_X(x) | GPU_Y(y) | GPU_OPCODE(FILL_RECTANGLE));

    gpu_write_word(GPU_RECT_WIDTH(width) | GPU_RECT_HEIGHT(height));
}

// DRAW_TRIANGLE.
static void gpu_draw_triangle(u32 x1, u32 y1, u32 x2, u32 y2, u32 x3, u32 y3) {
    gpu_write_word(GPU_X(x1) | GPU_Y(y1) | GPU_OPCODE(FILL_TRIANGLE));

    gpu_write_word(GPU_VERTEX_X(x2) | GPU_VERTEX_Y(y2));

    gpu_write_word(GPU_VERTEX_X(x3) | GPU_VERTEX_Y(y3));
}

// Append vertex color.
static void gpu_write_color(u8 r, u8 g, u8 b, u8 a) {
    gpu_write_word(GPU_COLOR_RED(r) | GPU_COLOR_GREEN(g) | GPU_COLOR_BLUE(b) | GPU_COLOR_ALPHA(a));
}

// Append texture coordinates.
static void gpu_write_uv(u16 u, u16 v) {
    gpu_write_word(GPU_UV_U(u) | GPU_UV_V(v));
}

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
