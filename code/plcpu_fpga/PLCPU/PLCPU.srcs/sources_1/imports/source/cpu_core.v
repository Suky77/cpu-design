// 修改自 cpu.v，将内存接口外移，并添加调试端口
`timescale 1ns / 1ps

module cpu_core(
    input         clk,          // CPU时钟
    input         rst,        // 高有效复位
    input  [31:0] Instr,        // 指令输入（来自指令存储器）
    input  [31:0] ReadData,     // 数据输入（来自数据存储器）
    output        MemWrite,     // 数据存储器写使能（单比特）
    output [31:0] PC,           // 当前PC（指令地址）
    output [31:0] ALUResult,    // 访存地址（ALU结果）
    output [31:0] WriteData,    // 写数据（写入数据存储器）
    input  [4:0]  reg_sel,      // 调试：要读取的寄存器编号
    output [31:0] reg_data      // 调试：读取的寄存器数据
);

// 内部信号定义（cpu.v 去掉 memory 实例）
wire pause, flush, forwardC; // 数据冒险停顿，控制冒险刷新，数据冒险旁路
wire [1: 0] forwardA, forwardB; // 数据冒险旁路

// IF阶段
wire [31: 0] if_pc, if_npc;

// ID阶段
wire [31: 0] id_pc, id_instr, id_imm32, id_rs1Data, id_rs2Data;
wire [4:  0] id_rd, id_rs1, id_rs2; // 寄存器地址

wire [6: 0] id_opcode, id_func7;
wire [2: 0] id_func3; 

wire id_writeReg; // 寄存器写信号
wire id_aluOut_WB_memOut, id_rs1Data_EX_PC; // 二路选择器

wire [1: 0] id_rs2Data_EX_imm32_4; // 三路选择器
wire [1: 0] id_PCSrc; // 无条件跳转
wire [1: 0] id_writeMem; // 写内存信号

wire [2: 0] id_readMem; // 读内存信号
wire [2: 0] id_extOP; // 立即数产生信号

wire [4: 0] id_aluc; // 控制 ALU运算

// EX阶段
wire ex_writeReg; // 寄存器写信号
wire ex_aluOut_WB_memOut, ex_rs1Data_EX_PC; // 二路选择器
wire ex_conditionBranch; // 条件分支

wire [1: 0] ex_rs2Data_EX_imm32_4; // 三路选择器
wire [1: 0] ex_PCSrc; // 无条件跳转
wire [1: 0] ex_writeMem; // 写内存信号

wire [2: 0] ex_readMem; // 读内存信号

wire [4: 0] ex_rd, ex_rs1, ex_rs2;
wire [4: 0] ex_aluc; // 控制ALU运算

wire [31: 0] ex_pc, ex_imm32, ex_rs1Data, ex_rs2Data, ex_true_rs1Data, ex_true_rs2Data;
wire [31: 0] ex_inAluA, ex_inAluB, ex_outAlu; // ALU的输入与输出
wire [31: 0] ex_pcImm, ex_rs1Imm; // 分支

// MEM阶段
wire me_aluOut_WB_memOut; // 二路选择器
wire me_writeReg; // 寄存器写信号
wire me_conditionBranch; // 条件分支

wire [1: 0] me_PCSrc; // 无条件跳转
wire [1: 0] me_writeMem; // 写内存信号

wire [2: 0] me_readMem; // 读内存信号

wire [4: 0] me_rd, me_rs2;

wire [31: 0] me_pcImm, me_rs1Imm; // 分支
wire [31: 0] me_outAlu, me_rs2Data, me_true_rs2Data, me_outMem;

// WB阶段
wire wb_aluOut_WB_memOut; 
wire wb_writeReg;

wire [4: 0] wb_rd;

wire [31: 0] wb_outMem, wb_outAlu, wb_rdData;

// 流水线各阶段实例化
// cpu.v 不包含 instruction_mem 和 data_mem 实例
npc NPC(
    .PCSrc(me_PCSrc),
    .condition_branch(me_conditionBranch),
    .pc(if_pc),
    .pcImm(me_pcImm),
    .rs1Imm(me_rs1Imm),

    .npc(if_npc),
    .flush(flush)
);

pc PC(
    .rst(rst),
    .clk(clk),
    .pause(pause),
    .flush(flush),
    .npc(if_npc),

    .pc(if_pc)
);

// 注意：原 instruction_mem 实例被移除，指令由外部 Instr 输入

// ********************************
//         if_id 寄存器
// ********************************
if_id IF_ID(
    .clk(clk),
    .rst(rst),
    .pause(pause),
    .flush(flush),

    .if_pc(if_pc),
    .if_instr(Instr),           // 来自外部，原为 if_instr

    .id_pc(id_pc),
    .id_instr(id_instr)
);

id ID(
    .instr(id_instr),

    // 译码的相关数据
    .opcode(id_opcode),
    .func3(id_func3),
    .func7(id_func7),
    .rd(id_rd),
    .rs1(id_rs1),
    .rs2(id_rs2)
);

controller CONTROLLER(
    .opcode(id_opcode),
    .func3(id_func3),
    .func7(id_func7),

    .aluc(id_aluc),
    .aluOut_WB_memOut(id_aluOut_WB_memOut),
    .rs1Data_EX_PC(id_rs1Data_EX_PC),
    .rs2Data_EX_imm32_4(id_rs2Data_EX_imm32_4),
    .write_reg(id_writeReg),
    .write_mem(id_writeMem),
    .read_mem(id_readMem),
    .extOP(id_extOP),
    .PCSrc(id_PCSrc)
);

// 寄存器堆：增加调试端口
rf RF(
    .rst(rst),
    .clk(clk),
    .write_reg(wb_writeReg),
    .rs1(id_rs1),
    .rs2(id_rs2),
    .target_reg(wb_rd),
    .write_rd_data(wb_rdData),

    .read_rs1_data(id_rs1Data),
    .read_rs2_data(id_rs2Data),

    .reg_sel(reg_sel),      // 新增调试选择
    .reg_data(reg_data)     // 新增调试输出
);

imm IMM(
    .instr(id_instr),
    .extOP(id_extOP),

    .imm_32(id_imm32)
);

hazard_detection HAZARD_DETECTION(
    .ex_readMem(ex_readMem),
    .ex_rd(ex_rd),
    .id_rs1(id_rs1),
    .id_rs2(id_rs2),

    .pause(pause)
);

// ********************************
//         id_ex 寄存器
// ********************************
id_ex ID_EX(
    .clk(clk),
    .rst(rst),
    .pause(pause),
    .flush(flush),

    .id_aluc(id_aluc),
    .id_aluOut_WB_memOut(id_aluOut_WB_memOut),
    .id_rs1Data_EX_PC(id_rs1Data_EX_PC),
    .id_rs2Data_EX_imm32_4(id_rs2Data_EX_imm32_4),
    .id_writeReg(id_writeReg),
    .id_writeMem(id_writeMem),
    .id_readMem(id_readMem),
    .id_PCSrc(id_PCSrc),
    .id_pc(id_pc),
    .id_rs1Data(id_rs1Data),
    .id_rs2Data(id_rs2Data),
    .id_imm32(id_imm32),
    .id_rd(id_rd),
    .id_rs1(id_rs1),
    .id_rs2(id_rs2),

    .ex_aluc(ex_aluc),
    .ex_aluOut_WB_memOut(ex_aluOut_WB_memOut),
    .ex_rs1Data_EX_PC(ex_rs1Data_EX_PC),
    .ex_rs2Data_EX_imm32_4(ex_rs2Data_EX_imm32_4),
    .ex_writeReg(ex_writeReg),
    .ex_writeMem(ex_writeMem),
    .ex_readMem(ex_readMem),
    .ex_PCSrc(ex_PCSrc),
    .ex_pc(ex_pc),
    .ex_rs1Data(ex_rs1Data),
    .ex_rs2Data(ex_rs2Data),
    .ex_imm32(ex_imm32),
    .ex_rd(ex_rd),
    .ex_rs1(ex_rs1),
    .ex_rs2(ex_rs2)
);

mux_3 MUX_FORWARD_A(
    .signal(forwardA),
    .a(ex_rs1Data),
    .b(me_outAlu),
    .c(wb_rdData),

    .out(ex_true_rs1Data)
);

mux_3 MUX_FORWARD_B(
    .signal(forwardB),
    .a(ex_rs2Data),
    .b(me_outAlu),
    .c(wb_rdData),

    .out(ex_true_rs2Data)
);

mux_2 MUX_EX_A(
    .signal(ex_rs1Data_EX_PC),
    .a(ex_true_rs1Data),
    .b(ex_pc),

    .out(ex_inAluA)
);

mux_3 MUX_EX_B(
    .signal(ex_rs2Data_EX_imm32_4),
    .a(ex_true_rs2Data),
    .b(ex_imm32),
    .c(32'd4),

    .out(ex_inAluB)
);

add_pc ADD_PC(
    .pc(ex_pc),
    .imm32(ex_imm32),
    .rs1Data(ex_true_rs1Data),

    .pcImm(ex_pcImm),
    .rs1Imm(ex_rs1Imm)
);

alu ALU(
    .aluc(ex_aluc),
    .a(ex_inAluA),
    .b(ex_inAluB),

    .out(ex_outAlu),
    .condition_branch(ex_conditionBranch)
);

forwarding FORWARDING(
    .me_writeReg(me_writeReg),
    .me_rd(me_rd),
    .wb_rd(wb_rd),
    .wb_writeReg(wb_writeReg),
    .ex_rs1(ex_rs1),
    .ex_rs2(ex_rs2),
    .me_rs2(me_rs2),

    .ex_forwardA(forwardA),
    .ex_forwardB(forwardB),
    .me_forwardC(forwardC)
);

// ********************************
//         ex_me 寄存器
// ********************************
ex_me EX_ME(
    .clk(clk),
    .rst(rst),
    .flush(flush),

    .ex_aluOut_WB_memOut(ex_aluOut_WB_memOut),
    .ex_writeReg(ex_writeReg),
    .ex_writeMem(ex_writeMem),
    .ex_readMem(ex_readMem),
    .ex_PCSrc(ex_PCSrc),
    .ex_conditionBranch(ex_conditionBranch),
    .ex_pcImm(ex_pcImm),
    .ex_rs1Imm(ex_rs1Imm),
    .ex_outAlu(ex_outAlu),
    .ex_rs2Data(ex_true_rs2Data),
    .ex_rd(ex_rd),
    .ex_rs2(ex_rs2),

    .me_aluOut_WB_memOut(me_aluOut_WB_memOut),
    .me_writeReg(me_writeReg),
    .me_writeMem(me_writeMem),
    .me_readMem(me_readMem),
    .me_PCSrc(me_PCSrc),
    .me_conditionBranch(me_conditionBranch),
    .me_pcImm(me_pcImm),
    .me_rs1Imm(me_rs1Imm),
    .me_outAlu(me_outAlu),
    .me_rs2Data(me_rs2Data),
    .me_rd(me_rd),
    .me_rs2(me_rs2)
);

mux_2 MUX_WB_DATA(
    .signal(forwardC),
    .a(me_rs2Data),
    .b(wb_rdData),

    .out(me_true_rs2Data)
);

// 注意：原 data_mem 实例被移除，读写操作改为外部接口
// 写使能转换：me_writeMem 非零则表示写
assign MemWrite = |me_writeMem;   // 只要写使能非0，即产生写信号

// 输出端口连接
assign PC        = if_pc;
assign ALUResult = me_outAlu;      // 访存地址（MEM阶段ALU结果）
assign WriteData = me_true_rs2Data; // 写数据

// 读数据直接来自外部输入，在 EX_ME 之后新增一个连线，用 ReadData 替代原有的 me_outMem，作为 me_wb 的输入。
wire [31:0] me_outMem_from_ext = ReadData;   // 外部读数据

// ********************************
//         me_wb 寄存器
// ********************************
me_wb ME_WB(
    .clk(clk),
    .rst(rst),
    .me_aluOut_WB_memOut(me_aluOut_WB_memOut),
    .me_writeReg(me_writeReg),
    .me_outMem(me_outMem_from_ext),   // 原为 me_outMem，现改为外部输入
    .me_outAlu(me_outAlu),
    .me_rd(me_rd),

    .wb_aluOut_WB_memOut(wb_aluOut_WB_memOut),
    .wb_writeReg(wb_writeReg),
    .wb_outMem(wb_outMem),
    .wb_outAlu(wb_outAlu),
    .wb_rd(wb_rd)
);

mux_2 MUX_WB(
    .signal(wb_aluOut_WB_memOut),
    .a(wb_outAlu),
    .b(wb_outMem),

    .out(wb_rdData)
);
endmodule