module soc #(
  parameter int CLK_FREQ = 27_000_000,
  parameter int BAUD_RATE = 9600,
  parameter ROM_SIZE = 512,
  parameter ROM_FILE = "rom_image.mem",
  parameter RAM_SIZE = 8192
)(
  input logic clk,
  input logic reset,
  input logic s2,

  // TEST
  output logic [5:0] led,

  // UART
  input logic uart_rxp,
  output logic uart_txp,

  output logic [2:0] TMDSp,
  output logic [2:0] TMDSn,

  output logic TMDSp_clock,
  output logic TMDSn_clock,

  output wire O_sdram_clk,
  output wire O_sdram_cke,
  output wire O_sdram_cs_n,
  output wire O_sdram_cas_n,
  output wire O_sdram_ras_n,
  output wire O_sdram_wen_n,
  inout wire [31:0] IO_sdram_dq,
  output wire [10:0] O_sdram_addr,
  output wire [1:0] O_sdram_ba,
  output wire [3:0] O_sdram_dqm
);

  logic [31:0] instruction_addr, instruction_data;
  logic [31:0] mem_addr, ram_addr, mem_write_data, mem_read_data;

  // Subtract ROM size
  assign ram_addr = mem_addr - 32'h00001000;

  logic mem_read, mem_write;
  logic mem_ready;
  logic [3:0] mem_byte_enable;

  logic clk_sdram, pll_locked;
  logic [1:0] reset_sync = 2'b11;
  logic system_reset;
  wire reset_request = reset || !pll_locked;

  /*SDRAM_PLL u_sdram_pll (
    .clkin  (clk),
    .reset  (reset),
    .clkout (system_clk),
    .clkoutp(clk_sdram),
    .lock   (pll_locked)
  );*/

  // Assert immediately; release after two locked system clock edges.
  always_ff @(posedge clk or posedge reset_request) begin
    if (reset_request)
      reset_sync <= 2'b11;
    else
      reset_sync <= {reset_sync[0], 1'b0};
  end

  assign system_reset = reset_sync[1];

  logic rom_enable;
  logic ram_enable;
  logic uart_enable;
  logic gpu_enable;

  logic ram_read;
  logic ram_write;
  logic ram_ready;

  logic [31:0] rom_data_read, ram_read_data, uart_read_data;

  bus_decoder u_bus_decoder (
    .address     (mem_addr),
    .rom_enable  (rom_enable),
    .ram_enable  (ram_enable),
    .uart_enable (uart_enable),
    .gpu_enable  (gpu_enable)
  );

  assign ram_read = mem_read && ram_enable;
  assign ram_write = mem_write && ram_enable;

  logic [7:0] uart_data = 8'h00;
  logic       uart_req = 0;
  logic       uart_ack = 0;
  logic       uart_pending = 0;

  logic uart_status_read;
  logic uart_tx_write;

  assign uart_status_read = mem_read && uart_enable && (mem_addr == 32'h00800004);
  assign uart_tx_write = mem_write && uart_enable && (mem_addr == 32'h00800000);

  logic uart_write_accept;

  assign uart_write_accept = uart_tx_write && !uart_pending;

  logic uart_write_seen = 1'b0;

  assign mem_read_data =
      rom_enable        ? rom_data_read :
      ram_enable        ? ram_read_data :
      uart_status_read  ? uart_read_data :
      32'b0;

  assign mem_ready = ram_enable ? ram_ready : uart_enable ? (uart_tx_write ? !uart_pending : 1'b1) : 1'b1;

  logic [1:0] ack_sync = 2'b00;
  logic [1:0] req_sync = 2'b00;

  logic       tx_start = 0;
  logic       tx_line;
  logic       tx_busy;

  assign uart_read_data = {
    31'b0,
    (tx_busy || uart_pending || tx_start)
  };

  uart_tx #(
    .CLK_FREQ  (CLK_FREQ),
    .BAUD_RATE (BAUD_RATE)
  ) u_tx (
    .clk   (clk),
    .rst   (system_reset),
    .start (tx_start),
    .data  (uart_data),
    .tx    (tx_line),
    .busy  (tx_busy)
  );

  always_ff @(posedge clk or posedge system_reset) begin
    if (system_reset) begin
      uart_data    <= 8'h00;
      uart_pending <= 1'b0;
      tx_start     <= 1'b0;
    end else begin
      tx_start <= 1'b0;

      // Capture the byte once, completing the bus write.
      if (uart_write_accept) begin
        uart_data    <= mem_write_data[7:0];
        uart_pending <= 1'b1;
      end

      // Hand the queued byte to the transmitter.
      if (uart_pending && !tx_busy) begin
        tx_start     <= 1'b1;
        uart_pending <= 1'b0;
      end
    end
  end

  assign uart_txp = tx_line;

  RV32I u_cpu (
    .clk              (clk),
    .reset            (system_reset),
    .s2               (s2),
    .instruction_addr (instruction_addr),
    .instruction_data (instruction_data),
    .mem_addr         (mem_addr),
    .mem_write_data   (mem_write_data),
    .mem_read_data    (mem_read_data),
    .mem_ready        (mem_ready),
    .mem_read         (mem_read),
    .mem_write        (mem_write),
    .mem_byte_enable  (mem_byte_enable)
  );

  GPU u_GPU (
    .clk        (clk),
    .rst        (system_reset),
    .TMDSp      (TMDSp),
    .TMDSn      (TMDSn),
    .TMDSp_clock(TMDSp_clock),
    .TMDSn_clock(TMDSn_clock)
  );

  ROM #(
    .ROM_SIZE(ROM_SIZE),
    .ROM_FILE(ROM_FILE)
  ) u_rom (
    .instruction_addr(instruction_addr),
    .instruction_data(instruction_data),

    .data_addr(mem_addr),
    .data_data(rom_data_read)
  );

  // soc.sv
  //assign system_clk = clk;  // 27 MHz
  assign clk_sdram  = ~clk; // 180 phase via inverter
  assign pll_locked = 1'b1; // force the reset-release logic to proceed

  RAM #(
    .RAM_SIZE  (RAM_SIZE),
    .DATA_WIDTH(32),
    .FREQ      (CLK_FREQ)
  ) u_ram (
    .clk         (clk),
    .clk_sdram   (clk_sdram),
    .reset       (system_reset),
    .addr        (ram_addr),
    .write_data  (mem_write_data),
    .read_data   (ram_read_data),
    .read_enable (ram_read),
    .write_enable(ram_write),
    .byte_enable (mem_byte_enable),
    .ready       (ram_ready),
    .O_sdram_clk (O_sdram_clk),
    .O_sdram_cke (O_sdram_cke),
    .O_sdram_cs_n(O_sdram_cs_n),
    .O_sdram_cas_n(O_sdram_cas_n),
    .O_sdram_ras_n(O_sdram_ras_n),
    .O_sdram_wen_n(O_sdram_wen_n),
    .IO_sdram_dq (IO_sdram_dq),
    .O_sdram_addr(O_sdram_addr),
    .O_sdram_ba  (O_sdram_ba),
    .O_sdram_dqm (O_sdram_dqm)
  );
  
  //assign led = ~instruction_addr[7:2];
  //assign led = ~uart_data[5:0];

endmodule: soc
