module mux_result(
    input wire [31:0] ALUresult,Memdata,pc4,
    input wire [1:0] Resultsrc,
    output reg [31:0] wdata
);
    
    always @(*) begin
        case(Resultsrc)
        2'b00: wdata=ALUresult;
        2'b01: wdata=Memdata;
        2'b10: wdata=pc4;
        default: wdata=ALUresult;
        endcase     
    end
endmodule