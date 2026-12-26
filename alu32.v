module alu32(
    input wire [31:0] a,b,
    input wire [3:0] ALUcontrol,
    output reg [31:0] result,
    output wire zero, lt,ltu
);
    always @(*) begin
        case(ALUcontrol)
        4'd0 : result = a+b;
        4'd1 : result = a-b;
        4'd2 : result = a&b;
        4'd3 : result = a^b;
        4'd4 : result = a|b;
        4'd5 : result = a<<b[4:0];
        4'd6 : result = a>>b[4:0];
        4'd7 : result = $signed(a)>>>b[4:0];
        4'd8 : result = $signed(a)<$signed(b)? 32'b1:32'b0;
        4'd9 : result = a<b? 32'b1:32'b0;
        default:result =32'b0;
        endcase
    end
        assign zero=(result==0);
        assign lt=($signed(a)<$signed(b));
        assign ltu=(a<b);
endmodule