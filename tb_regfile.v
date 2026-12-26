`timescale 1ns/1ps
module tb_regfile;
    reg clk = 0;
    reg rst = 0; 
    reg we = 0;
    reg [4:0]  rs1 = 0, rs2 = 0, rd = 0;
    reg [31:0] wdata = 0;
    wire [31:0] rdata1, rdata2;

    

    integer err = 0;
    integer k;

    regfile u_dut (
        .clk(clk), .we(we),
        .rs1(rs1), .rs2(rs2), .rd(rd),
        .wdata(wdata),
        .rdata1(rdata1), .rdata2(rdata2)
    );

    always #5 clk = ~clk;

    task check1;
        input [31:0]  exp;
        input [127:0] name;
        begin
            #1;
            if (rdata1 === exp) begin
                $display("pass %0s  got=%h", name, rdata1);
            end else begin
                err = err + 1;
                $display("FAIL %0s  got=%h exp=%h", name, rdata1, exp);
            end
        end
    endtask
        task check2;
        input [31:0]  exp;
        input [127:0] name;
        begin
            #1;
            if (rdata2 === exp) begin
                $display("pass %0s  got=%h", name, rdata2);
            end else begin
                err = err + 1;
                $display("FAIL %0s  got=%h exp=%h", name, rdata2, exp);
            end
        end
    endtask
    // 模块有两个输出时：把上面整段复制一份改名 check2，把 result 换成第二个信号

    initial begin
        $dumpfile("wave_regfile.vcd");
        $dumpvars(0, tb_regfile);
        
        we=1; rd=5'd1; wdata=32'h11111111;
        #10;  // 写入 x1
        we=1; rd=5'd2; wdata=32'h22222222;
        #10;  // 写入 x2
        rs1=5'd1;
        check1(32'h11111111, "x1");// 读 x1
        rs2=5'd2;
        check2(32'h22222222, "x2");// 读 x2
        we=0;// 关闭写入 读口必须工作
        rs1=5'd1;
        rs2=5'd2;
        check1(32'h11111111, "x1 hold");// 读 x1
        check2(32'h22222222, "x2 hold");// 读 x2

        we=1; rd=5'd0; wdata=32'hFFFFFFFF;
        #10; 
        rs1=5'd0;
        // 写入 x0，应该无效
        check1(32'h0, "x0"); // 读 x0 期望0
        we=0; rd=5'd3; wdata=32'hFFFFFFFF;
        #10;  // 写入 x3，we=0，应该无效
        rs1=5'd3;
        check1(32'hxxxxxxxx, "x3"); // 读 x3  没有写入，应该是 x
        we=1; rd=5'd5; wdata=32'h33333333;
        #10;  // 写入 x5
        rs1=5'd1;
        check1(32'h11111111, "x1 hold2");// 读 x1 验证是否独立
        rs2=5'd5;
        check2(32'h33333333, "x5");// 读 x5 验证独立性

        we=1; rd=5'd6; wdata=32'h55555555;
        #10;  // 写入 x6
        we=0; rd=5'd6; wdata=32'h66666666;
        #10;  // 写入 x6 写不进去
        rs1=5'd6;
        check1(32'h55555555, "x6");// 读 x6 验证独立性
        // 边界：rd=31, rs1=31
        we=1; rd=5'd31; wdata=32'h5A5A5A5A;
        @(posedge clk); #1;
        rs1=5'd31;
        check1(32'h5A5A5A5A, "x31 边界");

// 全 31 个寄存器循环写读
        for (k = 1; k < 32; k = k + 1) begin
            we=1; rd=k[4:0]; wdata=k;
                @(posedge clk); #1;
            end
        we=0;
        for (k = 1; k < 32; k = k + 1) begin
            rs1=k[4:0];#1;
        if (rdata1 !== k[31:0]) begin
            err=err+1; $display("FAIL rx%0d got=%h", k, rdata1);
        end
end

        if (err == 0) $display("PASS: all cases");
        else          $fatal(1, "FAILED: %0d case(s)", err);
        $finish;
    end
endmodule