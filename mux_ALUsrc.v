module mux_ALUsrc(
    input wire [31:0] rdata2,imm,
    input wire ALUsrc,
    output wire [31:0] SrcB
);
    assign SrcB=ALUsrc?imm:rdata2;
endmodule