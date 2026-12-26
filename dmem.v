// 数据存储器：同步写、异步读，按字寻址（低 2 位忽略）
// 接口对照 Harris 单周期数据通路： MemWrite=we, MemRead 隐含在 rdata 上
module dmem(
    input  wire        clk,
    input  wire        we,
    input  wire [31:0] addr,
    input  wire [31:0] wdata,
    output wire [31:0] rdata
);
    reg [31:0] ram [0:255];
    integer i;

    // 仿真初值：没写过的格子读 0（FPGA 上由 BRAM 初值承担）
    initial begin
        for (i = 0; i < 256; i = i + 1) ram[i] = 32'h0;
    end

    assign rdata = ram[addr[9:2]];

    always @(posedge clk) begin
        if (we)
            ram[addr[9:2]] <= wdata;
    end
endmodule
