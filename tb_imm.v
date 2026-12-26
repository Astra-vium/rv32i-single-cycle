`timescale 1ns/1ps
module tb_imm;
    reg [31:0]instr;
    wire [31:0] imm;
    integer err = 0;

    imm u_dut (.instr(instr), .imm(imm));

    task check;
        input [31:0]  instr;
        input [31:0]  exp;

        begin
            #1;
            if (imm !== exp) begin
                err = err + 1;
                $display("FAIL %0h got=%h exp=%h",instr,imm, exp);
            end
            else begin
                $display("pass %0h q=%h",instr, imm);
            end
        end
    endtask

    initial begin
        $dumpfile("wave_imm.vcd"); $dumpvars(0, tb_imm);

        instr = 32'h006280E3; check(instr, 32'h00000800); // beq x5,x6,8
        instr = 32'hFFC12423; check(instr, 32'hFFFFFFE8); // sw x31, -24(x2)
        instr = 32'h00A00113; check(instr, 32'h0000000A); // I (+) addi x2,x0,10
        instr = 32'hFFF10113; check(instr, 32'hFFFFFFFF); // I (-) addi x2,x2,-1
        instr = 32'h00002083; check(instr, 32'h00000000); // I    lw   x1,0(x0)
        instr = 32'h002080B3; check(instr, 32'h00000000); // R    add  x1,x1,x2  → imm 必须 0
        instr = 32'h123452B7; check(instr, 32'h12345000); // U    lui  x5,0x12345
        instr = 32'hFE011CE3; check(instr, 32'hFFFFFFF8); // B (-) bne x2,x0,-8
        instr = 32'hFF9FF06F; check(instr, 32'hFFFFFFF8); // J (-) jal x0,-8
        instr = 32'h008000EF; check(instr, 32'h00000008); // J (+) jal x1,8

        if (err == 0) $display("PASS: all cases");
        else          $display( "FAILED: %0d case(s)", err);
        $finish;
    end
endmodule