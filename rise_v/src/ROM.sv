module ROM
#(
  parameter ROM_SIZE,
  parameter ROM_FILE
)(
  // Instruction fetch port
  input  logic [31:0] instruction_addr,
  output logic [31:0] instruction_data,

  // Data read port
  input  logic [31:0] data_addr,
  output logic [31:0] data_data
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
    memory[00] = 32'h00002117;
    memory[01] = 32'h00010113;
    memory[02] = 32'h00000297;
    memory[03] = 32'h16b28293;
    memory[04] = 32'h00001317;
    memory[05] = 32'hff030313;
    memory[06] = 32'h00001397;
    memory[07] = 32'hfe838393;
    memory[08] = 32'h00737c63;
    memory[09] = 32'h0002ae03;
    memory[10] = 32'h01c32023;
    memory[11] = 32'h00428293;
    memory[12] = 32'h00430313;
    memory[13] = 32'hfedff06f;
    memory[14] = 32'h00001297;
    memory[15] = 32'hfc828293;
    memory[16] = 32'h00001317;
    memory[17] = 32'hfc030313;
    memory[18] = 32'h0062f863;
    memory[19] = 32'h0002a023;
    memory[20] = 32'h00428293;
    memory[21] = 32'hff5ff06f;
    memory[22] = 32'h00000097;
    memory[23] = 32'h0e4080e7;
    memory[24] = 32'h0000006f;
    memory[25] = 32'hff010113;
    memory[26] = 32'h00112623;
    memory[27] = 32'h00812423;
    memory[28] = 32'h01010413;
    memory[29] = 32'h00000013;
    memory[30] = 32'h008007b7;
    memory[31] = 32'h00478793;
    memory[32] = 32'h0007a783;
    memory[33] = 32'h0017f793;
    memory[34] = 32'hfe0798e3;
    memory[35] = 32'h00000013;
    memory[36] = 32'h00000013;
    memory[37] = 32'h00c12083;
    memory[38] = 32'h00812403;
    memory[39] = 32'h01010113;
    memory[40] = 32'h00008067;
    memory[41] = 32'hfe010113;
    memory[42] = 32'h00112e23;
    memory[43] = 32'h00812c23;
    memory[44] = 32'h02010413;
    memory[45] = 32'h00050793;
    memory[46] = 32'hfef407a3;
    memory[47] = 32'h00000097;
    memory[48] = 32'hfa8080e7;
    memory[49] = 32'h008007b7;
    memory[50] = 32'hfef44703;
    memory[51] = 32'h00e7a023;
    memory[52] = 32'h00000013;
    memory[53] = 32'h01c12083;
    memory[54] = 32'h01812403;
    memory[55] = 32'h02010113;
    memory[56] = 32'h00008067;
    memory[57] = 32'hfe010113;
    memory[58] = 32'h00112e23;
    memory[59] = 32'h00812c23;
    memory[60] = 32'h02010413;
    memory[61] = 32'hfea42623;
    memory[62] = 32'h0200006f;
    memory[63] = 32'hfec42783;
    memory[64] = 32'h00178713;
    memory[65] = 32'hfee42623;
    memory[66] = 32'h0007c783;
    memory[67] = 32'h00078513;
    memory[68] = 32'h00000097;
    memory[69] = 32'hf94080e7;
    memory[70] = 32'hfec42783;
    memory[71] = 32'h0007c783;
    memory[72] = 32'hfc079ee3;
    memory[73] = 32'h00000013;
    memory[74] = 32'h00000013;
    memory[75] = 32'h01c12083;
    memory[76] = 32'h01812403;
    memory[77] = 32'h02010113;
    memory[78] = 32'h00008067;
    memory[79] = 32'hff010113;
    memory[80] = 32'h00112623;
    memory[81] = 32'h00812423;
    memory[82] = 32'h01010413;
    memory[83] = 32'h000007b7;
    memory[84] = 32'h16078513;
    memory[85] = 32'h00000097;
    memory[86] = 32'hf90080e7;
    memory[87] = 32'hff1ff06f;
    memory[88] = 32'h6c6c6548;
    memory[89] = 32'h7266206f;
    memory[90] = 32'h52206d6f;
    memory[91] = 32'h49323356;
    memory[92] = 32'h000a21;
  end

  // >> 2 for alignment
  assign instruction_data = memory[instruction_addr >> 2];
  assign data_data        = memory[data_addr >> 2];

endmodule: ROM
