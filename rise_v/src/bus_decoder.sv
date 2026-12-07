module bus_decoder (
  input logic[31:0] address,

  output bit rom_enable,
  output bit ram_enable,
  output bit uart_enable,
  output bit gpu_enable
);

  always_comb begin
    rom_enable = 1'b0;
    ram_enable = 1'b0;
    uart_enable = 1'b0;
    gpu_enable = 1'b0;

    if (address <= 32'h00000FFF) begin
      // ROM: 4 KiB
      rom_enable = 1'b1;
    end
    else if (address >= 32'h00001000 &&  address <= 32'h007FFFFF) begin
      // RAM

      ram_enable = 1'b1;
    end
    else if (address >= 32'h00800000 && address <= 32'h00800004) begin
      // UART

      uart_enable = 1'b1;
    end
    else if (address >= 32'h00800008 && address <= 32'h0080000C) begin
      // GPU

      gpu_enable = 1'b1;
    end
  end

endmodule : bus_decoder
