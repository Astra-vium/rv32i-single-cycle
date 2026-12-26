module regfile(
    input  wire        clk, we,
    input  wire [4:0]  rs1, rs2, rd,
    input  wire [31:0] wdata,
    output wire [31:0] rdata1, rdata2
);
    reg [31:0] regs [0:31];

    // 读：组合输出，x0 恒为 0
    assign rdata1 = (rs1 == 5'd0) ? 32'b0 : regs[rs1];
    assign rdata2 = (rs2 == 5'd0) ? 32'b0 : regs[rs2];

    // 写：上升沿，x0 不可写
    always @(posedge clk) begin
        if (we && (rd != 5'd0))
            regs[rd] <= wdata;
    end
endmodule
