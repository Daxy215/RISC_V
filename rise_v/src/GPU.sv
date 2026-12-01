module GPU (
    input  logic clk,
    input  logic rst,

    output logic [2:0] TMDSp,
    output logic [2:0] TMDSn,

    output logic TMDSp_clock,
    output logic TMDSn_clock
);

    typedef enum logic [2:0] {
        DRAW_PIXEL     = 3'b000,
        DRAW_LINE      = 3'b001,
        FILL_RECTANGLE = 3'b010,
        FILL_TRIANGLE  = 3'b011
    } gpu_opcode_t;

    // Command header.
    typedef struct packed {
        logic [4:0]  possible_dot_size; // Can possibly be the dot_size IF it's a draw_pixel
        logic        alpha_blending;
        logic        multicolor;
        logic        textured;
        logic [9:0]  y;
        logic [10:0] x;
        logic [2:0]  opcode;
    } gpu_command_t;

    // Pixel geometry (dot size 0-3 = 1x1, 2x2, 4x4, 8x8).
    typedef struct packed {
        logic [27:0] reserved;
        logic [3:0]  dot_size;
    } gpu_pixel_t;

    // Line geometry.
    typedef struct packed {
        logic [6:0]  reserved;
        logic [3:0]  thickness;
        logic [9:0]  y2;
        logic [10:0] x2;
    } gpu_line_t;

    // Rectangle geometry.
    typedef struct packed {
        logic [10:0] reserved;
        logic [9:0]  height;
        logic [10:0] width;
    } gpu_rectangle_t;

    // Triangle geometry (one word each for vertices 2 and 3).
    typedef struct packed {
        logic [10:0] reserved;
        logic [9:0]  y;
        logic [10:0] x;
    } gpu_vertex_t;

    // Vertex color (RGBA8888).
    typedef struct packed {
        logic [7:0] red;
        logic [7:0] green;
        logic [7:0] blue;
        logic [7:0] alpha;
    } gpu_color_t;

    typedef logic [31:0] gpu_texture_address_t;

    typedef struct packed {
        logic [15:0] height;
        logic [15:0] width;
    } gpu_texture_size_t;

    // Normalized unsigned texture coordinates (one word per vertex).
    typedef struct packed {
        logic [15:0] v;
        logic [15:0] u;
    } gpu_uv_t;

    // Header, geometry, base color, extra colors, texture metadata, UVs.
    // Alpha blending uses vertex alpha and adds no words.
    function automatic logic [3:0] gpu_command_words(input gpu_command_t command);
        logic [2:0] vertices;
        logic [3:0] words;

        begin
            vertices = '0;
            words = '0;

            case (command.opcode)
                DRAW_PIXEL: begin
                    vertices = 3'd1;
                    words = 4'd0;
                end
                DRAW_LINE: begin
                    vertices = 3'd2;
                    words = 4'd3;
                end
                FILL_RECTANGLE: begin
                    vertices = 3'd2;
                    words = 4'd3;
                end
                FILL_TRIANGLE: begin
                    vertices = 3'd1;
                    words = 4'd4;
                end
                default: begin
                    vertices = '0;
                    words = '0;
                end
            endcase

            // Reserved opcodes have no defined command size.
            if (vertices != 0) begin
                if (command.multicolor)
                    words = words + {1'b0, vertices} - 4'd1;

                if (command.textured)
                    words = words + 4'd2 + {1'b0, vertices};
            end

            gpu_command_words = words;
        end
    endfunction

    // Clock generation.
    logic clk_TMDS;
    logic pixclk;
    logic pll_locked;
    logic reset;

    assign reset = rst || !pll_locked;

    Gowin_rPLL u_pll (
        .clkin  (clk),
        .reset  (rst),
        .clkout (clk_TMDS),
        .lock   (pll_locked)
    );

    CLKDIV #(
        .DIV_MODE("5"),
        .GSREN("false")
    ) u_clkdiv (
        .HCLKIN (clk_TMDS),
        .RESETN (!reset),
        .CLKOUT (pixclk),
        .CALIB  (1'b0)
    );

    // Video timing (1280x720 @ 60Hz)
    logic [10:0] counter_x;
    logic [9:0] counter_y;
    logic hsync, vsync, draw_area;

    always_ff @(posedge pixclk or posedge reset) begin
        if (reset) begin
            counter_x <= '0;
            counter_y <= '0;
        end

        else if (counter_x == 11'd1649) begin
            counter_x <= '0;

            if (counter_y == 10'd749) begin
                counter_y <= '0;
            end
            else
                counter_y <= counter_y + 10'd1;
        end

        else begin
            counter_x <= counter_x + 11'd1;
        end
    end

    always_comb begin
        draw_area = (counter_x < 1280) && (counter_y < 720);
        hsync = (counter_x >= 1390) && (counter_x < 1430);
        vsync = (counter_y >= 725) && (counter_y < 730);
        //vblank = !reset && (counter_y >= 720);
    end

    // Pixel generation
    logic [7:0] red, green, blue;
    logic [10:0] x = 500, y = 400;

    always_comb begin
        red   = 8'h00;
        green = 8'h00;
        blue  = 8'h00;

        if (counter_x >= (x) && counter_x < (x + 300) && counter_y >= (y) && counter_y < (y + 300)) begin
            red = 8'hFF;
            blue = 8'hFF;
        end
    end

    // TMDS encoding
    logic [9:0] tmds_data [2:0];

    TMDS_encoder u_encode_red (
        .clk  (pixclk),
        .VD   (red),
        .CD   (2'b00),
        .VDE  (draw_area),
        .TMDS (tmds_data[2])
    );

    TMDS_encoder u_encode_green (
        .clk  (pixclk),
        .VD   (green),
        .CD   (2'b00),
        .VDE  (draw_area),
        .TMDS (tmds_data[1])
    );

    TMDS_encoder u_encode_blue (
        .clk  (pixclk),
        .VD   (blue),
        .CD   ({vsync, hsync}),
        .VDE  (draw_area),
        .TMDS (tmds_data[0])
    );

    // Hardware serialization
    logic [2:0] serial_data;

    for (genvar i = 0; i < 3; i++) begin : g_tmds
        OSER10 u_serializer (
            .D0    (tmds_data[i][0]),
            .D1    (tmds_data[i][1]),
            .D2    (tmds_data[i][2]),
            .D3    (tmds_data[i][3]),
            .D4    (tmds_data[i][4]),
            .D5    (tmds_data[i][5]),
            .D6    (tmds_data[i][6]),
            .D7    (tmds_data[i][7]),
            .D8    (tmds_data[i][8]),
            .D9    (tmds_data[i][9]),

            .PCLK  (pixclk),
            .FCLK  (clk_TMDS),
            .RESET (reset),
            .Q     (serial_data[i])
        );

        TLVDS_OBUF u_output (
            .I  (serial_data[i]),
            .O  (TMDSp[i]),
            .OB (TMDSn[i])
        );
    end

    // Differential HDMI clock
    TLVDS_OBUF u_clock_output (
        .I  (pixclk),
        .O  (TMDSp_clock),
        .OB (TMDSn_clock)
    );

endmodule : GPU
