module uart_rx #(
  parameter int CLK_FREQ = 27_000_000,
  parameter int BAUD_RATE = 9600
) (
  input logic clk,
  input logic rst,
  input logic rx,
  output logic [7:0] data,
  output logic valid
);

  localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
  localparam int HALF_CLKS_PER_BIT = CLKS_PER_BIT / 2;

  typedef enum logic [1:0] {
    IDLE = 2'b00,
    START = 2'b01,
    DATA = 2'b10,
    STOP = 2'b11
  } uart_rx_state_t;

  uart_rx_state_t state;

  logic rx_sync_1;
  logic rx_sync_2;
  logic [15:0] clock_counter;
  logic [2:0] bit_index;
  logic [7:0] shift_register;

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      rx_sync_1 <= 1'b1;
      rx_sync_2 <= 1'b1;
    end else begin
      rx_sync_1 <= rx;
      rx_sync_2 <= rx_sync_1;
    end
  end

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      state <= IDLE;
      clock_counter <= '0;
      bit_index <= '0;
      shift_register <= '0;

      data <= '0;
      valid <= 1'b0;
    end else begin
      case (state)
        IDLE: begin
          valid <= 1'b0;
          clock_counter <= '0;
          bit_index <= '0;

          if (!rx_sync_2) begin
            state <= START;
          end
        end

        START: begin
          if (clock_counter == HALF_CLKS_PER_BIT - 1) begin
            clock_counter <= '0;

            if (!rx_sync_2) begin
              state <= DATA;
            end else begin
              state <= IDLE;
            end
          end else begin
            clock_counter <= clock_counter + 16'd1;
          end
        end

        DATA: begin
          if (clock_counter == CLKS_PER_BIT - 1) begin
            clock_counter <= '0;
            shift_register <= {rx_sync_2, shift_register[7:1]};

            if (bit_index == 3'd7) begin
              bit_index <= '0;
              state <= STOP;
            end else begin
              bit_index <= bit_index + 3'd1;
            end
          end else begin
            clock_counter <= clock_counter + 16'd1;
          end
        end

        STOP: begin
          if (clock_counter == CLKS_PER_BIT - 1) begin
            clock_counter <= '0;
            state <= IDLE;

            if (rx_sync_2) begin
              data <= shift_register;
              valid <= 1'b1;
            end
          end else begin
            clock_counter <= clock_counter + 16'd1;
          end
        end

        default: begin
          state <= IDLE;
        end
      endcase
    end
  end

endmodule : uart_rx
