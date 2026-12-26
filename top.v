module top(  
    input wire clk,rst,en
);
//\\\\\\\\\\\\\\\\\\\\\\\\\\\
    wire [1:0] PCsrc;
    wire [31:0] pcimm,pcnext,pc4,pcrs,ALUresult;
    assign pcrs=ALUresult;  //jalr//
    mux_PC u_mux_PC(
        .PCsrc(PCsrc),
        .pcimm(pcimm),
        .pcnext(pcnext),
        .pc4(pc4),
        .pcrs(pcrs)
    );

    //\\\\\\\\\\
    wire [31:0] addr;
    pc u_pc(
        .clk(clk),
        .en(en),
        .rst(rst),
        .pc_input(pcnext),
        .pc_output(addr)
    );
//\\\\\\\\\\\\\\\\\\\
    wire [31:0] instr;
    imem u_imem(
        .addr(addr),
        .instr(instr)
    );
//\\\\\\\\\\\\\\\\\\\\\
    wire Regwrite;
    wire [6:0] opcode;
    wire [31:0] wdata;
    wire [4:0] rs1,rs2,rd;
    wire [31:0] rdata1,rdata2;
    assign rs1 = (opcode == 7'b0110111) ? 0 : instr[19:15];
    assign rs2=instr[24:20];
    assign rd=instr[11:7];
    
    regfile u_regfile(
        .clk(clk),
        .we(Regwrite),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wdata(wdata),
        .rdata1(rdata1),
        .rdata2(rdata2)
    );
//\\\\\\\\\\\\\\\\\\\\\\\\\
    
    wire [2:0] f3;
    wire f7_5,zero,Memwrite,ALUsrc,Branch;
    wire [1:0] Resultsrc;
    wire [3:0] ALUcontrol;
    wire [2:0] Immsrc;
    wire lt,ltu;
    assign opcode=instr[6:0];
    assign f3=instr[14:12];
    assign f7_5=instr[30];

    controller u_controller(
        .opcode(opcode),
        .f3(f3),
        .f7_5(f7_5),
        .zero(zero),
        .PCsrc(PCsrc),
        .Resultsrc(Resultsrc),
        .Memwrite(Memwrite),
        .ALUcontrol(ALUcontrol),
        .ALUsrc(ALUsrc),
        .Immsrc(Immsrc),
        .Regwrite(Regwrite),
        .Branch(Branch),
        .lt(lt),
        .ltu(ltu)
    );
//\\\\\\\\\\\\\\\\\\\\\\\\\\\
    wire [31:7] instr_imm;
    wire [31:0] imm;    
    assign instr_imm={instr[31:7]};
    imm u_imm(
        .instr(instr_imm),
        .Immsrc(Immsrc),
        .imm(imm)
    );
//\\\\\\\\\\\\\\\\\\\\\\\
    wire [31:0] SrcB;
    mux_ALUsrc u_mux_ALUsrc(
        .rdata2(rdata2),
        .imm(imm),
        .ALUsrc(ALUsrc),
        .SrcB(SrcB)
    );
//\\\\\\\\\\\\\\\\\\\\\\\
    alu32 u_alu32(
        .a(rdata1),
        .b(SrcB),
        .ALUcontrol(ALUcontrol),
        .result(ALUresult),
        .zero(zero),
        .lt(lt),
        .ltu(ltu)
    );
//\\\\\\\\\\\\\\\\\\\\\\\\\
    wire [31:0] Memdata;
    dmem u_dmem(
        .clk(clk),
        .we(Memwrite),
        .addr(ALUresult),
        .wdata(rdata2),
        .rdata(Memdata)
    );
//\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
    mux_result u_mux_result(
        .ALUresult(ALUresult),
        .Memdata(Memdata),
        .pc4(pc4),
        .Resultsrc(Resultsrc),
        .wdata(wdata)
    );
//\\\\\\\\\\\\\\\\\\\\\\\\\\\\\
    pc4 u_pc4(
        .pc(addr),
        .pc4(pc4)
    ); 
//\\\\\\\\\\\\\\\\\\\\\
    pcimm u_pcimm(
        .imm(imm),
        .pc(addr),
        .pcimm(pcimm)
    );
endmodule