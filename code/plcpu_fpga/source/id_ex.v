module id_ex(
    input clk, rst, pause, flush,

    input id_aluOut_WB_memOut, id_rs1Data_EX_PC, id_writeReg,
    input [1: 0] id_rs2Data_EX_imm32_4, id_writeMem, id_PCSrc,
    input [2: 0] id_readMem,
    input [4: 0] id_aluc, id_rd, id_rs1, id_rs2,
    input [31: 0] id_pc, id_rs1Data, id_rs2Data, id_imm32,

    output reg ex_aluOut_WB_memOut, ex_rs1Data_EX_PC, ex_writeReg,
    output reg [1: 0] ex_rs2Data_EX_imm32_4, ex_writeMem, ex_PCSrc,
    output reg [2: 0] ex_readMem,
    output reg [4: 0] ex_aluc, ex_rd, ex_rs1, ex_rs2,
    output reg [31: 0] ex_pc, ex_rs1Data, ex_rs2Data, ex_imm32
);

always @(posedge clk) begin
    if(rst || pause || flush)begin
        ex_aluc <= 5'b00000;
        ex_aluOut_WB_memOut <= 1'b0;
        ex_rs1Data_EX_PC <= 1'b0;
        ex_rs2Data_EX_imm32_4 <= 2'b01;
        ex_writeReg <= 1'b1;
        ex_writeMem <= 2'b00;
        ex_readMem <= 3'b000;
        ex_PCSrc <= 2'b00;
        ex_pc <= 32'h0;
        ex_rs1Data <= 32'd0;
        ex_rs2Data <= 32'd0;
        ex_imm32 <= 32'd0;
        ex_rd <= 5'd0;
        ex_rs1 <= 5'd0;
        ex_rs2 <= 5'd0;
    end else begin
        ex_aluc <= id_aluc;
        ex_aluOut_WB_memOut <= id_aluOut_WB_memOut;
        ex_rs1Data_EX_PC <= id_rs1Data_EX_PC;
        ex_rs2Data_EX_imm32_4 <= id_rs2Data_EX_imm32_4;
        ex_writeReg <= id_writeReg;
        ex_writeMem <= id_writeMem;
        ex_readMem <= id_readMem;
        ex_PCSrc <= id_PCSrc;
        ex_pc <= id_pc;
        ex_rs1Data <= id_rs1Data;
        ex_rs2Data <= id_rs2Data;
        ex_imm32 <= id_imm32;
        ex_rd <= id_rd;
        ex_rs1 <= id_rs1;
        ex_rs2 <= id_rs2;
    end
end
endmodule