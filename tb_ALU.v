`timescale 1ns / 1ps
module tb_alu32;
    reg [31:0] a,b;
    reg [3:0] op;
    wire [31:0] result;
    wire zero, lt,ltu;

    alu32 u_alu32 (
        .a(a), .b(b), .op(op), .result(result),.zero(zero),.lt(lt),.ltu(ltu)
    );


    task check;
        input[31:0]exp;
        input [127:0]name;
        begin
            #10;
            if (result===exp) 
                $display("pass %0s %0d",name,result);
            else 
                $display("fail %0s ,got%0d, exp%0d",name,result,exp);
            
        end
    endtask

    initial begin
        $dumpfile("wave_alu32.vcd");
        $dumpvars(0,tb_alu32);
        a = 32'd10; b = 32'd5;
        op = 4'd0; check(32'd15,  "ADD  10+5");
        op = 4'd1; check(32'd5,  "SUB  10-5");
        op = 4'd2; check(32'd0,  "AND  10&5");
        op = 4'd3; check(32'd15, "XOR  10^5");
        op = 4'd4; check(32'd15, "OR   10|5");
        op = 4'd5; check(10<<5, "SLL  10<<5");     // 10<<5 = 320

        // 逻辑右移：无符号补 0
        a = 32'h80000000; b = 32'd2;
        op = 4'd6; check(32'h20000000, "SRL  0x80000000>>2");

        // 算术右移：有符号补 1
        a= 32'hFFFFFFF7; b = 32'd4;
        op = 4'd7; check(32'hFFFFFFFF, "SRA  0xFFFFFFF7>>>2");

        // slt 有符号：1 < 5 ?
        a = 32'd1; b = 32'd5;
        op = 4'd8; check(32'd1, "SLT  1<5");
        op = 4'd9; check(32'd1, "SLTU 1<5");

        // 关键区分点：-1 vs 0xFFFFFFFF
        a = 32'hFFFFFFFF;  b = 32'd1;
        op = 4'd8; check(32'd1, "SLT  -1<1  ");
        op = 4'd9; check(32'd0, "SLTU 4G<1  ");

        // 再验证一次反向：5 < 1 ?
        a = 32'd5; b = 32'd1;
        op = 4'd8;  check(32'd0, "SLT  5<1");
        op = 4'd9;  check(32'd0, "SLTU 5<1");

        // zero 标志：a-a=0，zero 应=1
        a = 32'd7; b = 32'd7; op = 4'd1;
        #10;
        if (zero === 1'b1) $display("pass ZERO 7-7==0");
        else               $display("fail ZERO got %b", zero);

        $finish;
    end
endmodule