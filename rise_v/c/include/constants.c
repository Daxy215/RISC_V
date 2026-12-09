// UART
#define UART_STATUS (*(volatile unsigned int *)0x800004)
#define UART_TX     (*(volatile unsigned int *)0x800000)
#define UART_BUSY   (1 << 0)

// GPU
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
#define GPU_X(v)            (((u32)(v) & 0x7FF)  << 3)
#define GPU_Y(v)            (((u32)(v) & 0x3FF)  << 14)
#define GPU_TEXTURED        (1u << 24)
#define GPU_MULTICOLOR      (1u << 25)
#define GPU_ALPHA_BLENDING  (1u << 26)
#define GPU_DOT_SIZE(v)     (((u32)(v) & 0x1F)   << 27)

// Additional word encoders.
#define GPU_LINE_X2(v)        (((u32)(v) & 0x7FF) << 0)
#define GPU_LINE_Y2(v)        (((u32)(v) & 0x3FF) << 11)
#define GPU_LINE_THICKNESS(v) (((u32)(v) & 0xF)   << 21)

#define GPU_VERTEX_X(v)      (((u32)(v) & 0x7FF) << 0)
#define GPU_VERTEX_Y(v)       (((u32)(v) & 0x3FF) << 11)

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
