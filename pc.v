module pc(
    input wire clk,en,rst,
    input wire [31:0] pc_input,
    output wire [31:0] pc_output
);
    reg32 u_pc(
        .clk(clk),
        .en(en),
        .rst(rst),
        .d(pc_input),
        .q(pc_output)
    );
endmodule