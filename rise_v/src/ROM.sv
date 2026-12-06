module ROM
#(
  parameter ROM_SIZE,
  parameter ROM_FILE
)(
  input [31:0] addr,

  output [31:0] result
);

  logic [31:0] memory [ROM_SIZE - 1:0];

  initial begin
    $display("Loading rom.");
    //$readmemh(ROM_FILE, memory, 0, ROM_SIZE - 1);

    /*memory[0] = 32'h00500093;
    memory[1] = 32'h00a00113;
    memory[2] = 32'h002081b3;
    memory[3] = 32'h40110233;
    memory[4] = 32'h008000B7; // lui x1, 0x800 -> 0x00800000 UART
    memory[5] = 32'h05500113;
    memory[6] = 32'h00208023;
    memory[7] = 32'hFF5FF06F;*/

    // According to: https://www.aboutrv.com/en/tools/disassembler?code=NTMwMTAxMTM%3D
    memory[00] = 32'h00000117;
    memory[01] = 32'h4f010113;
    memory[02] = 32'h00000097;
    memory[03] = 32'h08c080e7;
    memory[04] = 32'h0000006f;
    memory[05] = 32'hff010113;
    memory[06] = 32'h00112623;
    memory[07] = 32'h00812423;
    memory[08] = 32'h01010413;
    memory[09] = 32'h00000013;
    memory[10] = 32'h008007b7;
    memory[11] = 32'h00478793;
    memory[12] = 32'h0007a783;
    memory[13] = 32'h0017f793;
    memory[14] = 32'hfe0798e3;
    memory[15] = 32'h00000013;
    memory[16] = 32'h00000013;
    memory[17] = 32'h00c12083;
    memory[18] = 32'h00812403;
    memory[19] = 32'h01010113;
    memory[20] = 32'h00008067;
    memory[21] = 32'hfe010113;
    memory[22] = 32'h00112e23;
    memory[23] = 32'h00812c23;
    memory[24] = 32'h02010413;
    memory[25] = 32'h00050793;
    memory[26] = 32'hfef407a3;
    memory[27] = 32'h00000097;
    memory[28] = 32'hfa8080e7;
    memory[29] = 32'h008007b7;
    memory[30] = 32'hfef44703;
    memory[31] = 32'h00e7a023;
    memory[32] = 32'h00000013;
    memory[33] = 32'h01c12083;
    memory[34] = 32'h01812403;
    memory[35] = 32'h02010113;
    memory[36] = 32'h00008067;
    memory[37] = 32'hff010113;
    memory[38] = 32'h00112623;
    memory[39] = 32'h00812423;
    memory[40] = 32'h01010413;
    memory[41] = 32'h04100513;
    memory[42] = 32'h00000097;
    memory[43] = 32'hfac080e7;
    memory[44] = 32'h04200513;
    memory[45] = 32'h00000097;
    memory[46] = 32'hfa0080e7;
    memory[47] = 32'h04300513;
    memory[48] = 32'h00000097;
    memory[49] = 32'hf94080e7;
    memory[50] = 32'h04400513;
    memory[51] = 32'h00000097;
    memory[52] = 32'hf88080e7;
    memory[53] = 32'h00a00513;
    memory[54] = 32'h00000097;
    memory[55] = 32'hf7c080e7;
    memory[56] = 32'hfc5ff06f;
  end

  // >> 2 for alignment
  assign result = memory[addr >> 2];

endmodule: ROM
