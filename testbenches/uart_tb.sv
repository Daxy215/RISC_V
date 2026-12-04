module uart_tb;

  localparam int CLK_FREQ = 27_000_000;
  localparam int BAUD_RATE = 9600;
  localparam int CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

  logic clk = 0;
  logic reset = 1;

  logic       tx_start = 0;
  logic [7:0] tx_data = 8'h00;
  logic       tx_line;
  logic       tx_busy;

  logic       rx_drive = 1;
  logic       loopback = 1;
  logic       rx_line;
  logic [7:0] rx_data;
  logic       rx_valid;

  int valid_count = 0;

  assign rx_line = loopback ? tx_line : rx_drive;

  uart_tx #(
    .CLK_FREQ  (CLK_FREQ),
    .BAUD_RATE (BAUD_RATE)
  ) u_tx (
    .clk   (clk),
    .rst   (reset),
    .start (tx_start),
    .data  (tx_data),
    .tx    (tx_line),
    .busy  (tx_busy)
  );

  uart_rx #(
    .CLK_FREQ  (CLK_FREQ),
    .BAUD_RATE (BAUD_RATE)
  ) u_rx (
    .clk   (clk),
    .rst   (reset),
    .rx    (rx_line),
    .data  (rx_data),
    .valid (rx_valid)
  );

  always #5 clk = ~clk;

  always @(posedge clk) begin
    if (rx_valid) begin
      valid_count++;
    end
  end

  initial begin
    logic [7:0] value;

    repeat (2) @(negedge clk);
    reset = 0;

    repeat (4) @(negedge clk);

    assert (tx_line === 1'b1 && tx_busy === 1'b0)
        else $fatal(1, "TX not idle after reset");

    assert (rx_valid === 1'b0)
        else $fatal(1, "RX valid after reset");

    loopback_test(8'h00);
    loopback_test(8'hff);
    loopback_test(8'ha5);
    loopback_test(8'h5a);
    loopback_test(8'h48);

    for (int i = 0; i < 8; i++) begin
      value = 8'h01 << i;

      loopback_test(value);
    end

    loopback = 0;

    serial_test(8'h00);
    serial_test(8'hff);
    serial_test(8'hc3);
    serial_test(8'h3c);
    serial_test(8'h81);

    @(negedge clk);

    valid_count = 0;
    rx_drive = 0;

    repeat (CLKS_PER_BIT / 4) @(posedge clk);

    rx_drive = 1;

    repeat (CLKS_PER_BIT * 12) @(posedge clk);

    assert (valid_count == 0)
        else $fatal(1, "RX accepted a glitch on the line");

    $display("PASS: uart");

    $finish;
  end

  task automatic send_byte(
      input logic [7:0] value
  );

    @(negedge clk);

    tx_data = value;
    tx_start = 1;

    @(negedge clk);

    tx_start = 0;

  endtask

  task automatic check_tx_frame(
      input logic [7:0] expected
  );

    @(negedge tx_line);

    repeat (CLKS_PER_BIT / 2) @(posedge clk);

    assert (tx_line === 1'b0)
        else $fatal(1, "Incorrect start bit: 0b%0b expected: 0b0", tx_line);

    assert (tx_busy === 1'b1)
        else $fatal(1, "TX not busy during frame");

    for (int i = 0; i < 8; i++) begin
      repeat (CLKS_PER_BIT) @(posedge clk);

      assert (tx_line === expected[i])
          else $fatal(1, "Incorrect tx data bit %0d: 0b%0b expected: 0b%0b", i, tx_line, expected[i]);
    end

    repeat (CLKS_PER_BIT) @(posedge clk);

    assert (tx_line === 1'b1)
        else $fatal(1, "Incorrect stop bit: 0b%0b expected: 0b1", tx_line);

    repeat (CLKS_PER_BIT) @(posedge clk);

    @(negedge clk);

    assert (tx_busy === 1'b0)
        else $fatal(1, "TX still busy after frame");

    assert (tx_line === 1'b1)
        else $fatal(1, "TX line not idle after frame");

  endtask

  task automatic wait_for_rx(
      input logic [7:0] expected
  );

    int timeout;

    timeout = 0;

    while (!rx_valid && timeout < CLKS_PER_BIT * 12) begin
      @(negedge clk);

      timeout++;
    end

    assert (rx_valid === 1'b1)
        else $fatal(1, "RX valid timeout");

    assert (rx_data === expected)
        else $fatal(1, "Incorrect rx_data: 0x%0h expected: 0x%0h", rx_data, expected);

  endtask

  task automatic send_serial(
      input logic [7:0] value
  );

    rx_drive = 0;

    repeat (CLKS_PER_BIT) @(posedge clk);

    for (int i = 0; i < 8; i++) begin
      rx_drive = value[i];

      repeat (CLKS_PER_BIT) @(posedge clk);
    end

    rx_drive = 1;

    repeat (CLKS_PER_BIT) @(posedge clk);

  endtask

  task automatic loopback_test(
      input logic [7:0] value
  );

    $display("testing loopback byte: 0x%0h", value);

    fork
      send_byte(value);
      check_tx_frame(value);
      wait_for_rx(value);
    join

    $display("PASS: 0x%02h", value);

  endtask

  task automatic serial_test(
      input logic [7:0] value
  );

    $display("testing serial byte: 0x%0h", value);

    fork
      send_serial(value);
      wait_for_rx(value);
    join

    $display("PASS: 0x%02h", value);

  endtask

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars;
  end

endmodule
