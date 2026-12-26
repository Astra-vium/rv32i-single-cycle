`timescale 1ns/1ps
// 单周期全集验收：72 条指令，覆盖已实现的全部指令
module tb_top;
    reg clk = 0, rst = 0, en = 1;
    always #5 clk = ~clk;
    top u_top(.clk(clk), .rst(rst), .en(en));

    integer err = 0;

    task chk(input [31:0] got, input [31:0] exp, input [8*10-1:0] nm);
        begin
            if (got === exp) $display("  OK   %-8s = %h", nm, got);
            else begin
                $display("  FAIL %-8s got=%h  expect=%h", nm, got, exp);
                err = err + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("wave_.vcd");
        $dumpvars(0, tb_top);
        rst = 0;
        repeat (2) @(negedge clk);
        rst = 1;
        repeat (90) @(posedge clk);
        #1;

        chk(u_top.u_regfile.regs[2], 32'h0000000A, "x2");
        chk(u_top.u_regfile.regs[3], 32'hFFFFFFFD, "x3");
        chk(u_top.u_regfile.regs[4], 32'h00000064, "x4");
        chk(u_top.u_regfile.regs[5], 32'h00000002, "x5");
        chk(u_top.u_regfile.regs[6], 32'h00000055, "x6");
        chk(u_top.u_regfile.regs[7], 32'h00000042, "x7");
        chk(u_top.u_regfile.regs[9], 32'h00000001, "x9");
        chk(u_top.u_regfile.regs[10], 32'h00000007, "x10");
        chk(u_top.u_regfile.regs[11], 32'h0000000D, "x11");
        chk(u_top.u_regfile.regs[12], 32'h00000028, "x12");
        chk(u_top.u_regfile.regs[13], 32'h00000000, "x13");
        chk(u_top.u_regfile.regs[14], 32'h00000001, "x14");
        chk(u_top.u_regfile.regs[15], 32'hFFFFFFF7, "x15");
        chk(u_top.u_regfile.regs[16], 32'h00000002, "x16");
        chk(u_top.u_regfile.regs[17], 32'hFFFFFFFF, "x17");
        chk(u_top.u_regfile.regs[18], 32'hFFFFFFFF, "x18");
        chk(u_top.u_regfile.regs[19], 32'h00000008, "x19");
        chk(u_top.u_regfile.regs[20], 32'h0000000F, "x20");
        chk(u_top.u_regfile.regs[21], 32'h0000000A, "x21");
        chk(u_top.u_regfile.regs[22], 32'h0000001A, "x22");
        chk(u_top.u_regfile.regs[23], 32'hFFFFFFF5, "x23");
        chk(u_top.u_regfile.regs[24], 32'h00000001, "x24");
        chk(u_top.u_regfile.regs[25], 32'h00000001, "x25");
        chk(u_top.u_regfile.regs[26], 32'h00000050, "x26");
        chk(u_top.u_regfile.regs[27], 32'h00000005, "x27");
        chk(u_top.u_regfile.regs[28], 32'hFFFFFFFE, "x28");
        chk(u_top.u_regfile.regs[29], 32'h12345000, "x29");
        chk(u_top.u_regfile.regs[30], 32'h0000000A, "x30");
        chk(u_top.u_regfile.regs[31], 32'hFFFFFFFD, "x31");
        chk(u_top.u_dmem.ram[25], 32'h0000000A, "mem[25]");
        chk(u_top.u_dmem.ram[26], 32'hFFFFFFFD, "mem[26]");
        if (err == 0) $display("\nALL PASS  (31 项)");
        else          $display("\nFAIL %0d 项", err);
        $finish;
    end
endmodule
