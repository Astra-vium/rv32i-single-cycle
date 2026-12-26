module pc4(
    input wire [31:0] pc,
    output reg [31:0] pc4
);
    always @(*) begin
        pc4=pc+4;
    end
endmodule