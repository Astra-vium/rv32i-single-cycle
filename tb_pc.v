`timescale 1ns/1ps
module tb_pc;
    reg         clk, en, rst;
    reg  [31:0] d;
    wire [31:0] q;

    pc u_dut (.clk(clk), .en(en), .rst(rst), .pc_input(d), .pc_output(q));

    initial clk = 0;               // ← 必须初始化，否则永远 x
    always #5 clk = ~clk;

    integer err = 0;

    task check;
        input [31:0]  exp;
        input [127:0] name;
        begin
            #1;                    // 让 DUT 稳定（组合 + 时序边沿都稳）
            if (q !== exp) begin
                err = err + 1;
                $display("FAIL %0s got=%h exp=%h", name, q, exp);
            end else begin
                $display("pass %0s q=%h", name, q);
            end
        end
    endtask

    initial begin
        $dumpfile("wave_pc.vcd");
        $dumpvars(0, tb_pc);

        // ── 复位序列：active-low，先拉 0 复位，再拉 1 释放 ──
        rst = 0; en = 0; d = 32'hDEADBEEF;
        #10;
        check(32'h00000000, "1.reset async (0)");

        // ===== 用例区：一条一行 check(...) =====
        // 2. 释放复位、en=0：q 保持 0
        rst=1;en=0;d=32'hFFFFFFFF;
        #10
        check(32'h00000000,"2.rst");
        // 3. en=1：时钟沿后 load d
        rst=1;en=1;d=32'hABCDEFFF;
        #10
        check(32'hABCDEFFF,"3.enload");
        // 4. en=0：hold
        rst=1;en=0;d=32'h12345678;
        #10
        check(32'hABCDEFFF,"4.hold");
        // 5. 再 load
        rst=1;en=1;d=32'h87654321;
        #10
        check(32'h87654321,"5.enload2");
        // 6. 复位清空（异步）
        rst=0;en=1;d=32'hFFFFFFFF;
        #1
        check(32'h00000000,"6.reset async (1)");
        // 7. 复位期间 en=1 也不 load
        // 8. 释放复位 hold 0
        // =====================================

        if (err == 0) $display("==== ALL PASS ====");
        else          $display("==== %0d FAIL ====", err);
        $finish;
    end
endmodule