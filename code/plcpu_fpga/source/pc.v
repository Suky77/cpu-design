module pc(
    input rst, clk, pause, flush,
    input [31: 0] npc,

    output reg [31: 0] pc
);

always @(posedge clk) begin
    if(rst) begin
        pc <= 32'h0;
    end else if(flush) begin
        pc <= npc;
    end else if(pause) begin
        // 空操作
        // 阻止寄存器值改变
    end else begin
        pc <= npc;
    end 
end

endmodule