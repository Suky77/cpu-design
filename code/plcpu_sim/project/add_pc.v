module add_pc(
    input [31: 0] pc, imm32, rs1Data,

    output reg [31: 0] pcImm, rs1Imm
);

always @(*) begin
    pcImm = pc + imm32;
    rs1Imm = rs1Data + imm32;
end
endmodule