// ============================================================
// 主译码 + ALU 译码（两层）
//   第一层：opcode → 控制线 + ALUopcode（这条路怎么走）
//   第二层：ALUopcode + f3 + f7_5 → ALUcontrol（具体算哪个）
// 顶层连线：.f3(instr[14:12])  .f7_5(instr[30])  .zero(alu_zero)
//
// 相对上一版的改动：
//   ① ALUcontrol 用 alu32 的真实编号（0=add 1=sub 2=and 3=xor 4=or
//      5=sll 6=srl 7=sra 8=slt 9=sltu）
//   ② ALUopcode 加默认值（防锁存器）
//   ③ Resultsrc / PCsrc 扩成 2 位
//   ④ 补 jal / jalr；auipc 暂不做（要 PC+imm 加法器，V3 再加）
// ============================================================
module controller(
    input  wire [6:0] opcode,
    input  wire [2:0] f3,
    input  wire       f7_5,
    input  wire       zero,
    input  wire       lt,ltu,
    output reg  [1:0] PCsrc,        // 00 PC+4 / 01 PCTarget / 10 ALUResult(jalr)
    output reg  [1:0] Resultsrc,    // 00 ALU / 01 存储器 / 10 PC+4
    output reg        Memwrite,
    output reg  [3:0] ALUcontrol,
    output reg        ALUsrc,
    output reg  [2:0] Immsrc,
    output reg        Regwrite,
    output reg        Branch
);
    localparam OP_R      = 7'b0110011;
    localparam OP_I_ALU  = 7'b0010011;
    localparam OP_LOAD   = 7'b0000011;
    localparam OP_STORE  = 7'b0100011;
    localparam OP_BRANCH = 7'b1100011;
    localparam OP_JAL    = 7'b1101111;
    localparam OP_JALR   = 7'b1100111;
    localparam OP_LUI    = 7'b0110111;

    reg [1:0] ALUopcode;    // 第一层的产出，第二层的输入
    reg       jump;         // 无条件跳（jal / jalr）
    reg       jumpreg;      // jalr：目标来自 ALU 结果

    // ================= 第一层：看 opcode =================
    always @(*) begin
        // 默认值：先给全，防锁存器，也防漏赋值
        Branch    = 1'b0;
        Resultsrc = 2'b00;
        Memwrite  = 1'b0;
        ALUsrc    = 1'b0;
        Regwrite  = 1'b0;
        Immsrc    = 3'b000;
        ALUopcode = 2'b00;
        jump      = 1'b0;
        jumpreg   = 1'b0;

        case (opcode)
            OP_R: begin                    // add sub and or xor sll srl sra slt sltu
                Regwrite  = 1'b1;
                ALUsrc    = 1'b0;
                Resultsrc = 2'b00;
                Immsrc    = 3'b000;        // R 型没有立即数
                ALUopcode = 2'b10;         // 看 f3
            end

            OP_I_ALU: begin                // addi andi ori xori slti slli srli srai
                Regwrite  = 1'b1;
                ALUsrc    = 1'b1;
                Resultsrc = 2'b00;
                Immsrc    = 3'b001;        // I 型
                ALUopcode = 2'b11;         // 看 f3，但 000 不看 f7_5
            end

            OP_LOAD: begin                 // lb lh lw lbu lhu
                Regwrite  = 1'b1;
                ALUsrc    = 1'b1;
                Resultsrc = 2'b01;         // 写回存储器数据
                Immsrc    = 3'b001;
                ALUopcode = 2'b00;         // 地址 = rs1 + imm
            end

            OP_STORE: begin                // sb sh sw
                Memwrite  = 1'b1;
                ALUsrc    = 1'b1;
                Resultsrc = 2'b00;         // 不写回，填 0 别填 x
                Immsrc    = 3'b010;        // S 型
                ALUopcode = 2'b00;
            end

            OP_BRANCH: begin               // beq bne blt bge bltu bgeu
                Branch    = 1'b1;
                ALUsrc    = 1'b0;
                Resultsrc = 2'b00;         // 不写回
                Immsrc    = 3'b011;        // B 型
                ALUopcode = 2'b01;         // sub，看 zero
            end

            OP_JAL: begin                  // jal x1, off
                Regwrite  = 1'b1;
                ALUsrc    = 1'b0;          // 不用 ALU，填 0
                Resultsrc = 2'b10;         // 写回 PC+4
                Immsrc    = 3'b101;        // J 型
                ALUopcode = 2'b00;
                jump      = 1'b1;
                jumpreg   = 1'b0;          // 目标是 PCTarget
            end

            OP_JALR: begin                 // jalr x1, imm(x5)
                Regwrite  = 1'b1;
                ALUsrc    = 1'b1;          // 目标 = rs1 + imm，ALU 参与
                Resultsrc = 2'b10;         // 写回 PC+4
                Immsrc    = 3'b001;        // ！！I 型，不是 J 型
                ALUopcode = 2'b00;         // add
                jump      = 1'b1;
                jumpreg   = 1'b1;          // 目标是 ALU 结果
            end

            OP_LUI: begin                  // lui x5, imm
                Regwrite  = 1'b1;
                ALUsrc    = 1'b1;          // x0 + imm = imm
                Resultsrc = 2'b00;
                Immsrc    = 3'b100;        // U 型
                ALUopcode = 2'b00;
            end

            default: begin
                // 未定义指令：保持默认值 → 不写寄存器、不写存储器
            end
        endcase
    end

    // ================= 第二层：ALUopcode 决定 ALUcontrol =================
    always @(*) begin
        case (ALUopcode)
            2'b00: ALUcontrol = 4'd0;                        // 加
            2'b01: ALUcontrol = 4'd1;                        // 减
            2'b10: case (f3)                                 // R 型：f3 是运算
                    3'b000: ALUcontrol = f7_5 ? 4'd1 : 4'd0;   // sub : add
                    3'b001: ALUcontrol = 4'd5;                  // sll
                    3'b010: ALUcontrol = 4'd8;                  // slt
                    3'b011: ALUcontrol = 4'd9;                  // sltu
                    3'b100: ALUcontrol = 4'd3;                  // xor
                    3'b101: ALUcontrol = f7_5 ? 4'd7 : 4'd6;    // sra : srl
                    3'b110: ALUcontrol = 4'd4;                  // or
                    default: ALUcontrol = 4'd2;                 // and
                endcase
            2'b11: case (f3)                                 // I 型：f3 是运算
                    3'b000: ALUcontrol = 4'd0;                  // addi：永远加！
                    3'b001: ALUcontrol = 4'd5;                  // slli
                    3'b010: ALUcontrol = 4'd8;                  // slti
                    3'b011: ALUcontrol = 4'd9;                  // sltiu
                    3'b100: ALUcontrol = 4'd3;                  // xori
                    3'b101: ALUcontrol = f7_5 ? 4'd7 : 4'd6;    // srai : srli
                    3'b110: ALUcontrol = 4'd4;                  // ori
                    default: ALUcontrol = 4'd2;                 // andi
                endcase
            default: ALUcontrol = 4'd0;
        endcase
        if (jump)
            PCsrc = jumpreg ? 2'd2 : 2'd1;   // jalr → ALUResult；jal → PCTarget
        else
            PCsrc = 2'd0;                    // PC + 4
///\\\\\\\\\\\\\\\\\\\\\\\\
        if(Branch) begin
        case(f3)
        3'b000: if(zero) 
                PCsrc=1;
        3'b001: if(~zero)
                PCsrc=1;
        3'b100: if(lt)
                PCsrc=1;
        3'b101: if(~lt)
                PCsrc=1;
        3'b110: if(ltu)
                PCsrc=1;
        3'b111: if(~ltu)
                PCsrc=1;
        default :PCsrc=0;
        endcase
        

        end
        // PCsrc 最后算，因为它要看 zero 和 jump

// 分支成立 → PCTarget

    end
endmodule
