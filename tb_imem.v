`timescale 1ns/1ps
module tb_imem;
    reg  [31:0] addr;
    wire [31:0] instr;

    integer k;
    integer err = 0;          // ① 声明时就清 0
    reg [31:0] base;

    imem u_imem (.addr(addr), .instr(instr));

    task check;
    input [31:0] exp;
    input [255:0] name;
        begin
            if (instr === exp) begin
                $display("pass %0s  addr=%0d instr=%h", name, addr, instr);
            end else begin
                $display("FAIL %0s  addr=%0d exp=%h got=%h", name, addr, exp, instr);
                err = err + 1;                            // ② 失败也计数
            end
        end
    endtask

    initial begin
        $dumpfile("wave_imem.vcd");
        $dumpvars(0, tb_imem);

        // ── 1. 主干 ─────────────────────────────────
        #10 addr = 32'd0;   #10; check(32'h00000093, "1.main");
        // ── 2. 低 2 位被忽略（addr=3 落 rom[0]）─────
        #10 addr = 32'd3;   #10; check(32'h00000093, "2.low2");
        // ── 3. 回绕（1024 落 rom[0]）────────────────
        #10 addr = 32'd1024; #10; check(32'h00000093, "3.wrap");
        // ── 4. 未初始化格子，规格为 0 ───────────────
        #10 addr = 32'd24;  #10; check(32'h00000000, "4.zero");

        // ── 5. 不变量：低 2 位不参与译码 ─────────────
        for (k = 0; k < 1024; k = k + 1) begin
            addr = k & 32'hFFFF_FFFC; #10; base = instr;   // 对齐地址读一次
            addr = k;                 #10;                 // 原地址读一次
            if (instr !== base) begin
                $display("FAIL 5.low2 k=%0d got=%h base=%h", k, instr, base);
                err = err + 1;
            end
        end
        $display("pass 5.low2 invariant  (1024 addr)");

        // ── 6. rom[6:255] 必须全 0 ───────────────────
        for (k = 24; k < 1024; k = k + 1) begin
            addr = k; #10;
            if (instr !== 32'h0) begin
                $display("FAIL 6.zero k=%0d addr=%0d got=%h", k, addr, instr);
                err = err + 1;
            end
        end
        $display("pass 6.zero invariant  (rom[6:255])");

        if (err == 0) $display("PASS: all cases");
        else          $fatal(1, "FAILED: %0d case(s)", err);   // ③ 失败返回非 0
        $finish;
    end
endmodule
