#ifndef GPU
#define GPU

# include "../constants.c"
# include "../utils.c"

void gpu_write_word(u32 word) {
    GPU_COMMAND = word;
}

u32 gpu_status() {
    return GPU_STATUS;
}

// DRAW_PIXEL.
void gpu_draw_pixel(u32 x, u32 y, u32 dot_size) {
    gpu_write_word(GPU_DOT_SIZE(dot_size) | GPU_X(x) | GPU_Y(y) | GPU_OPCODE(DRAW_PIXEL));
}

// DRAW_LINE.
void gpu_draw_line(u32 x1, u32 y1, u32 x2, u32 y2, u32 thickness) {
    gpu_write_word(GPU_X(x1) | GPU_Y(y1) | GPU_OPCODE(DRAW_LINE));

    gpu_write_word(GPU_LINE_X2(x2) | GPU_LINE_Y2(y2) | GPU_LINE_THICKNESS(thickness));
}

// DRAW_RECTANGLE.
void gpu_draw_rectangle(u32 x, u32 y, u32 width, u32 height) {
    gpu_write_word(GPU_X(x) | GPU_Y(y) | GPU_OPCODE(FILL_RECTANGLE));

    gpu_write_word(GPU_RECT_WIDTH(width) | GPU_RECT_HEIGHT(height));
}

// DRAW_TRIANGLE.
void gpu_draw_triangle(u32 x1, u32 y1, u32 x2, u32 y2, u32 x3, u32 y3) {
    gpu_write_word(GPU_X(x1) | GPU_Y(y1) | GPU_OPCODE(FILL_TRIANGLE));

    gpu_write_word(GPU_VERTEX_X(x2) | GPU_VERTEX_Y(y2));

    gpu_write_word(GPU_VERTEX_X(x3) | GPU_VERTEX_Y(y3));
}

// Append vertex color.
void gpu_write_color(u8 r, u8 g, u8 b, u8 a) {
    gpu_write_word(GPU_COLOR_RED(r) | GPU_COLOR_GREEN(g) | GPU_COLOR_BLUE(b) | GPU_COLOR_ALPHA(a));
}

// Append texture coordinates.
void gpu_write_uv(u16 u, u16 v) {
    gpu_write_word(GPU_UV_U(u) | GPU_UV_V(v));
}

#endif // GPU
