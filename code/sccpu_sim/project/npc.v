module npc(
    input [1: 0] PCSrc,
    input condition_branch,
    input [31: 0] pc, pcImm, rs1Imm,

    output reg [31: 0] npc
);

always @(*) begin
    if(PCSrc == 2'b01) begin
        npc = pcImm;
    end else if(PCSrc == 2'b10) begin 
        npc = rs1Imm;
    end else if(condition_branch) begin 
        npc = pcImm;
    end else begin 
        npc = pc + 4;
    end
end

endmodule