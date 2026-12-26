`timescale 1ns/1ps
module tb_dmem;
    reg clk = 1, we;
    reg [31:0] addr, wdata;
    wire [31:0] rdata;

    integer err = 0;
    integer k;

    dmem u_dut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0]  exp;
        input [127:0] name;
        begin
            #1;
            if (rdata === exp) begin
                $display("pass %0s  got=%h", name, rdata);
            end else begin
                err = err + 1;
                $display("FAIL %0s  got=%h exp=%h", name, rdata, exp);
            end
        end
    endtask

    initial begin
        $dumpfile("wave_dmem.vcd");
        $dumpvars(0, tb_dmem);

        // ===== 1~4：基本读写 + 地址截断 =====
        we=1; addr=0; wdata=32'h00000500;
        @(posedge clk); #1;
        we=0;
        check(32'h00000500, "1.write0");

        we=1; addr=4; wdata=32'h12345678;
        @(posedge clk); #1;
        we=0;
        check(32'h12345678, "2.write4");
        addr=7;
        check(32'h12345678, "3.read7");

        addr=12;
        check(32'h00000000, "4.read12");

        // ===== 7. 全 256 字写入，再读回 =====
        for (k = 0; k < 256; k = k + 1) begin
            we=1; addr=k*4; wdata=k;
            @(posedge clk);
            #1;                       // 沿之后再换下一组，否则 dmem 会采到新值
        end
        we=0;
        for (k = 0; k < 256; k = k + 1) begin
            addr=k*4; #1;
            if (rdata !== k[31:0]) begin
                err = err + 1;
                $display("FAIL loop k=%0d got=%h exp=%h", k, rdata, k[31:0]);
            end
        end
        $display("pass 7.loop 256 字");

        // ===== 8. 错开 3 字节再读：低 2 位必须被忽略 =====
        for (k = 0; k < 256; k = k + 1) begin
            addr=k*4+3; #1;
            if (rdata !== k[31:0]) begin
                err = err + 1;
                $display("FAIL align k=%0d got=%h exp=%h", k, rdata, k[31:0]);
            end
        end
        $display("pass 8.loop 256 字错位读");

        // ===== 5~6. 两个地址互不干扰 =====
        we=1; addr=4; wdata=32'hABCDABCD;
        @(posedge clk); #1;
        we=1; addr=8; wdata=32'hAAAAFFFF;
        @(posedge clk); #1;
        we=0; addr=4;
        check(32'hABCDABCD, "5.read4");
        addr=8;
        check(32'hAAAAFFFF, "6.read8");

        // ===== 9. we=0 时数据塞进去也不能写 =====
        we=1; addr=64; wdata=32'h11111111;
        @(posedge clk); #1;
        we=0;            wdata=32'h22222222;
        @(posedge clk); #1;
        check(32'h11111111, "9.we=0 不能写");

        if (err == 0) $display("PASS: all cases");
        else          $fatal(1, "FAILED: %0d case(s)", err);
        $finish;
    end
endmodule

