module imem(
    input wire [31:0] addr,
    output wire [31:0] instr
);
    reg [31:0] rom[0:255] ;
    integer i;
    assign instr= rom[addr[9:2]];// 解释address从0开始 4+一位 但是100就是4  截断完之后就是1  
    initial begin
        for (i = 0; i < 256; i = i + 1) rom[i] = 32'h0;   // 先全清 0，规格：没装代码的格子读 0
        for (i = 0; i < 256; i = i + 1) rom[i] = 32'h0;
        rom[0] = 32'h00A00113;   // 0x000 addi x2,  x0, 10
        rom[1] = 32'hFFD00193;   // 0x004 addi x3,  x0, -3
        rom[2] = 32'h00200293;   // 0x008 addi x5,  x0, 2
        rom[3] = 32'h06400213;   // 0x00C addi x4,  x0, 100
        rom[4] = 32'h00000393;   // 0x010 addi x7,  x0, 0
        rom[5] = 32'h00000493;   // 0x014 addi x9,  x0, 0
        rom[6] = 32'h00310533;   // 0x018 add  x10, x2, x3
        rom[7] = 32'h403105B3;   // 0x01C sub  x11, x2, x3
        rom[8] = 32'h00511633;   // 0x020 sll  x12, x2, x5
        rom[9] = 32'h003126B3;   // 0x024 slt  x13, x2, x3
        rom[10] = 32'h00313733;   // 0x028 sltu x14, x2, x3
        rom[11] = 32'h003147B3;   // 0x02C xor  x15, x2, x3
        rom[12] = 32'h00515833;   // 0x030 srl  x16, x2, x5
        rom[13] = 32'h4051D8B3;   // 0x034 sra  x17, x3, x5
        rom[14] = 32'h00316933;   // 0x038 or   x18, x2, x3
        rom[15] = 32'h003179B3;   // 0x03C and  x19, x2, x3
        rom[16] = 32'h00510A13;   // 0x040 addi  x20, x2, 5
        rom[17] = 32'h01412C13;   // 0x044 slti  x24, x2, 20
        rom[18] = 32'h01413C93;   // 0x048 sltiu x25, x2, 20
        rom[19] = 32'hFFF14B93;   // 0x04C xori  x23, x2, -1
        rom[20] = 32'h01016B13;   // 0x050 ori   x22, x2, 16
        rom[21] = 32'h00F17A93;   // 0x054 andi  x21, x2, 15
        rom[22] = 32'h00311D13;   // 0x058 slli  x26, x2, 3
        rom[23] = 32'h00115D93;   // 0x05C srli  x27, x2, 1
        rom[24] = 32'h4011DE13;   // 0x060 srai  x28, x3, 1
        rom[25] = 32'h12345EB7;   // 0x064 lui x29, 0x12345   <-------问题在这里 这里有一个关键的地方 
        rom[26] = 32'h00222023;   // 0x068 sw  x2, 0(x4)
        rom[27] = 32'h00022F03;   // 0x06C lw  x30, 0(x4)
        rom[28] = 32'h00322223;   // 0x070 sw  x3, 4(x4)
        rom[29] = 32'h00422F83;   // 0x074 lw  x31, 4(x4)
//\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
        rom[30] = 32'h00210463;   // 0x078 beq  x2, x2, T0
        rom[31] = 32'h06438393;   // 0x07C addi x7, x7, 100
        rom[32] = 32'h00138393;   // 0x080 addi x7, x7, 1
        rom[33] = 32'h00311463;   // 0x084 bne  x2, x3, T1
        rom[34] = 32'h06438393;   // 0x088 addi x7, x7, 100
        rom[35] = 32'h00138393;   // 0x08C addi x7, x7, 1
        rom[36] = 32'h0021C463;   // 0x090 blt  x3, x2, T2
        rom[37] = 32'h06438393;   // 0x094 addi x7, x7, 100
        rom[38] = 32'h00138393;   // 0x098 addi x7, x7, 1
        rom[39] = 32'h00315463;   // 0x09C bge  x2, x3, T3
        rom[40] = 32'h06438393;   // 0x0A0 addi x7, x7, 100
        rom[41] = 32'h00138393;   // 0x0A4 addi x7, x7, 1
        rom[42] = 32'h00316463;   // 0x0A8 bltu x2, x3, T4
        rom[43] = 32'h06438393;   // 0x0AC addi x7, x7, 100
        rom[44] = 32'h00138393;   // 0x0B0 addi x7, x7, 1
        rom[45] = 32'h0021F463;   // 0x0B4 bgeu x3, x2, T5
        rom[46] = 32'h06438393;   // 0x0B8 addi x7, x7, 100
        rom[47] = 32'h00138393;   // 0x0BC addi x7, x7, 1
        rom[48] = 32'h00310463;   // 0x0C0 beq  x2, x3, N0
        rom[49] = 32'h00A38393;   // 0x0C4 addi x7, x7, 10
        rom[50] = 32'h00000013;   // 0x0C8 addi x0, x0, 0
        rom[51] = 32'h00211463;   // 0x0CC bne  x2, x2, N1
        rom[52] = 32'h00A38393;   // 0x0D0 addi x7, x7, 10
        rom[53] = 32'h00000013;   // 0x0D4 addi x0, x0, 0
        rom[54] = 32'h00314463;   // 0x0D8 blt  x2, x3, N2
        rom[55] = 32'h00A38393;   // 0x0DC addi x7, x7, 10
        rom[56] = 32'h00000013;   // 0x0E0 addi x0, x0, 0
        rom[57] = 32'h0021D463;   // 0x0E4 bge  x3, x2, N3
        rom[58] = 32'h00A38393;   // 0x0E8 addi x7, x7, 10
        rom[59] = 32'h00000013;   // 0x0EC addi x0, x0, 0
        rom[60] = 32'h0021E463;   // 0x0F0 bltu x3, x2, N4
        rom[61] = 32'h00A38393;   // 0x0F4 addi x7, x7, 10
        rom[62] = 32'h00000013;   // 0x0F8 addi x0, x0, 0
        rom[63] = 32'h00317463;   // 0x0FC bgeu x2, x3, N5
        rom[64] = 32'h00A38393;   // 0x100 addi x7, x7, 10
        rom[65] = 32'h00000013;   // 0x104 addi x0, x0, 0
        rom[66] = 32'h00C000EF;   // 0x108 jal  x1, func
        rom[67] = 32'h00148493;   // 0x10C addi x9, x9, 1
        rom[68] = 32'h00C0006F;   // 0x110 jal  x0, end
        rom[69] = 32'h05500313;   // 0x114 addi x6, x0, 0x55
        rom[70] = 32'h00008067;   // 0x118 jalr x0, 0(x1)
        rom[71] = 32'h00000013;   // 0x11C nop                 → 程序结束
    
            end
endmodule
