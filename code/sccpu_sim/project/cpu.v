module cpu (
    input  clk,      // 时钟信号
    input  rst       // 复位信号（高有效）
);

// ----------------------------------------------------------------------
// 内部连线定义
// ----------------------------------------------------------------------

// PC 相关
wire [31:0] pc, npc;

// 指令存储器输出
wire [31:0] instruction;

// 指令分解信号
wire [6:0] opcode, func7;
wire [2:0] func3;
wire [4:0] rd, rs1, rs2;

// 控制信号
wire        aluOut_WB_memOut;  // 写回数据选择：0=ALU结果，1=内存数据
wire        rs1Data_EX_PC;     // ALU 输入A选择：0=rs1数据，1=PC
wire        write_reg;         // 寄存器堆写使能
wire [1:0]  rs2Data_EX_imm32_4; // ALU 输入B选择：00=rs2, 01=imm32, 10/11=4
wire [1:0]  write_mem;         // 内存写模式：00=无，01=字，10=半字，11=字节
wire [1:0]  PCSrc;             // 下一条PC来源：00=PC+4，01=pcImm，10=rs1Imm
wire [2:0]  read_mem;          // 内存读模式（含符号扩展标志）
wire [2:0]  extOP;             // 立即数扩展模式
wire [4:0]  aluc;              // ALU 操作码

// 寄存器堆数据
wire [31:0] read_rs1_data, read_rs2_data;

// 立即数
wire [31:0] imm_32;

// ALU 输入（经过多路器）
wire [31:0] alu_a, alu_b;

// ALU 输出
wire [31:0] alu_out;
wire        condition_branch;

// 内存读数据
wire [31:0] mem_out;

// 写回数据（到寄存器堆）
wire [31:0] write_rd_data;

// 跳转地址计算
wire [31:0] pcImm;          // PC + 立即数偏移（用于分支/JAL）
wire [31:0] rs1Imm;         // rs1 + 立即数 & ~1（用于JALR）

// 常数 4
wire [31:0] const4 = 32'd4;

// ----------------------------------------------------------------------
// 跳转地址生成
// ----------------------------------------------------------------------
assign pcImm  = pc + imm_32;
assign rs1Imm = (read_rs1_data + imm_32) & ~32'b1;  // 最低位清零（JALR要求）

// ----------------------------------------------------------------------
// 模块实例化
// ----------------------------------------------------------------------

// 程序计数器 (PC)
pc PC (
    .rst (rst),
    .clk (clk),
    .npc (npc),
    .pc  (pc)
);

// 指令存储器 (IMEM)
imem IMEM (
    .pc          (pc),
    .instruction (instruction)
);

// 指令译码器 (ID)
id ID (
    .instr (instruction),
    .opcode (opcode),
    .func3  (func3),
    .func7  (func7),
    .rd     (rd),
    .rs1    (rs1),
    .rs2    (rs2)
);

// 控制器 (Controller)
controller CONTROLLER (
    .opcode (opcode),
    .func7  (func7),
    .func3  (func3),
    .aluOut_WB_memOut (aluOut_WB_memOut),
    .rs1Data_EX_PC    (rs1Data_EX_PC),
    .write_reg        (write_reg),
    .rs2Data_EX_imm32_4 (rs2Data_EX_imm32_4),
    .write_mem        (write_mem),
    .PCSrc            (PCSrc),
    .read_mem         (read_mem),
    .extOP            (extOP),
    .aluc             (aluc)
);

// 立即数生成单元 (IMM)
imm IMM (
    .instr  (instruction),
    .extOP  (extOP),
    .imm_32 (imm_32)
);

// 寄存器堆 (RF)
rf RF (
    .rst            (rst),
    .clk            (clk),
    .write_reg      (write_reg),
    .rs1            (rs1),
    .rs2            (rs2),
    .target_reg     (rd),
    .write_rd_data  (write_rd_data),
    .read_rs1_data  (read_rs1_data),
    .read_rs2_data  (read_rs2_data)
);

// ALU 输入 A 多路器（rs1 或 PC）
mux_2 MUX_ALU_A (
    .signal (rs1Data_EX_PC),
    .a      (read_rs1_data),
    .b      (pc),
    .out    (alu_a)
);

// ALU 输入 B 多路器（rs2, imm32, 或 4）
mux_3 MUX_ALU_B (
    .signal (rs2Data_EX_imm32_4),
    .a      (read_rs2_data),
    .b      (imm_32),
    .c      (const4),
    .out    (alu_b)
);

// 算术逻辑单元 (ALU)
alu ALU (
    .aluc (aluc),
    .a    (alu_a),
    .b    (alu_b),
    .out  (alu_out),
    .condition_branch (condition_branch)
);

// 数据存储器 (DMEM)
dmem DMEM (
    .clk        (clk),
    .rst        (rst),
    .write_mem  (write_mem),
    .read_mem   (read_mem),
    .address    (alu_out),       // 地址来自ALU结果
    .write_data (read_rs2_data), // 写数据来自rs2
    .out_mem    (mem_out)
);

// 写回数据多路器（ALU结果 或 内存数据）
mux_2 MUX_WB (
    .signal (aluOut_WB_memOut),
    .a      (alu_out),
    .b      (mem_out),
    .out    (write_rd_data)
);

// 下一条 PC 计算单元 (NPC)
npc NPC (
    .PCSrc          (PCSrc),
    .condition_branch (condition_branch),
    .pc             (pc),
    .pcImm          (pcImm),
    .rs1Imm         (rs1Imm),
    .npc            (npc)
);

endmodule