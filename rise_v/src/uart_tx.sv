module uart_tx #(
  parameter int CLK_FREQ = 27_000_000,
  parameter int BAUD_RATE = 9600
)

(
  input logic clk,
  input logic rst,
  input logic start,
  input logic [7:0] data,
  output logic tx,
  output logic busy
);

  localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

  typedef enum logic [1:0] {
    IDLE = 2'b00,
    START = 2'b01,
    DATA = 2'b10,
    STOP = 2'b11
  } uart_tx_state_t;

  uart_tx_state_t state;

  logic [15:0] clock_counter;
  logic [2:0] bit_index;
  logic [7:0] shift_register;

  always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
      state <= IDLE;
      clock_counter <= '0;
      bit_index <= '0;
      shift_register <= '0;
      tx <= 1'b1;
      busy <= 1'b0;
    end else begin
      case (state)
        IDLE: begin
          tx <= 1'b1;
          clock_counter <= '0;
          bit_index <= '0;

          if (start) begin
            shift_register <= data;
            busy <= 1'b1;
            state <= START;
          end else begin
            busy <= 1'b0;
          end
        end

        START: begin
          tx <= 1'b0;

          if (clock_counter == CLKS_PER_BIT - 1) begin
            clock_counter <= '0;
            state <= DATA;
          end else begin
            clock_counter <= clock_counter + 16'd1;
          end
        end

        DATA: begin
          tx <= shift_register[bit_index];

          if (clock_counter == CLKS_PER_BIT - 1) begin
            clock_counter <= '0;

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
          tx <= 1'b1;

          if (clock_counter == CLKS_PER_BIT - 1) begin
            clock_counter <= '0;
            busy <= 1'b0;
            state <= IDLE;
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

endmodule : uart_tx
