module pc(
    input rst, clk,
    input [31: 0] npc,

    output reg [31: 0] pc
);

always @(posedge clk) begin
    if(rst) begin
        pc <= 32'h0;
    end else begin
        pc <= npc;
    end 
end

endmodule