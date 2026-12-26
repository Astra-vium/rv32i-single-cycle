module reg32(
    input  wire clk,en,rst,
    input  wire [31:0] d,
    output reg [31:0] q
);
    always @(posedge clk or negedge rst) begin
        if(!rst)
        q<=32'b0;
        else if(en)
        q<=d;
    end

endmodule