module ex_me(
    input clk, rst, flush,

    input ex_aluOut_WB_memOut, ex_writeReg, ex_conditionBranch,
    input [1: 0] ex_writeMem, ex_PCSrc,
    input [2: 0] ex_readMem,
    input [4: 0] ex_rd, ex_rs2,
    input [31: 0] ex_pcImm, ex_rs1Imm, ex_outAlu, ex_rs2Data,

    output reg me_aluOut_WB_memOut, me_writeReg, me_conditionBranch,
    output reg [1: 0] me_writeMem, me_PCSrc,
    output reg [2: 0] me_readMem,
    output reg [4: 0] me_rd, me_rs2,
    output reg [31: 0] me_pcImm, me_rs1Imm, me_outAlu, me_rs2Data
);

always @(posedge clk) begin
    if(rst || flush) begin
        me_aluOut_WB_memOut = 1'b0;
        me_writeReg = 1'b1;
        me_writeMem = 2'b00;
        me_readMem = 3'b000;
        me_PCSrc = 2'b00;
        me_conditionBranch = 1'b0;
        me_pcImm = 32'd0;
        me_rs1Imm = 32'd0;
        me_outAlu = 32'd0;
        me_rs2Data = 32'd0;
        me_rd = 5'd0;
        me_rs2 = 5'd0;
    end else begin
        me_aluOut_WB_memOut <= ex_aluOut_WB_memOut;
        me_writeReg <= ex_writeReg;
        me_writeMem <= ex_writeMem;
        me_readMem <= ex_readMem;
        me_PCSrc <= ex_PCSrc;
        me_conditionBranch <= ex_conditionBranch;
        me_pcImm <= ex_pcImm;
        me_rs1Imm <= ex_rs1Imm;
        me_outAlu <= ex_outAlu;
        me_rs2Data <= ex_rs2Data;
        me_rd <= ex_rd;
        me_rs2 <= ex_rs2;
    end
    
end

endmodule