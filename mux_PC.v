module mux_PC (
    input wire [31:0] pcrs,pc4,pcimm,//pc+4,jalr,pc立即数如b型和jal型
    input wire [1:0]  PCsrc,
    output reg [31:0] pcnext
);
    always @(*) begin
        case(PCsrc)
        2'b00: pcnext=pc4;
        2'b01: pcnext=pcimm;
        2'b10: pcnext=pcrs;
        default: pcnext=pc4;
        endcase
            
    end
endmodule