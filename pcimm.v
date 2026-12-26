module pcimm(
    input wire [31:0] pc,
    input wire [31:0] imm,
    output reg [31:0] pcimm
);
    always @(*) begin
        pcimm=pc+imm;
    end
endmodule