module rvsccpu (
    input         clk,          // CPU时钟
    input         reset,        // 复位（高有效）
    input  [31:0] inst_in,      // 来自指令存储器的指令
    input  [31:0] Data_in,      // 来自数据存储器/IO的读数据
    output        mem_w,        // 数据存储器写使能
    output [31:0] PC_out,       // 当前PC
    output [31:0] Addr_out,     // 数据存储器地址（来自ALU结果）
    output [31:0] Data_out,     // 数据存储器写数据（来自rs2）
    input  [4:0]  reg_sel,      // 调试用寄存器选择
    output [31:0] reg_data      // 调试用寄存器数据
);

// ----------------------------------------------------------------------
// 内部连线定义
// ----------------------------------------------------------------------
wire [31:0] pc, npc;

// 指令分解信号
wire [6:0] opcode, func7;
wire [2:0] func3;
wire [4:0] rd, rs1, rs2;

// 控制信号
wire        aluOut_WB_memOut;   // 写回数据选择：0=ALU结果，1=内存数据
wire        rs1Data_EX_PC;      // ALU输入A选择：0=rs1数据，1=PC
wire        write_reg;          // 寄存器堆写使能
wire [1:0]  rs2Data_EX_imm32_4; // ALU输入B选择：00=rs2, 01=imm32, 10/11=4
wire [1:0]  write_mem;          // 内存写模式（00=无，01=字，10=半字，11=字节）
wire [1:0]  PCSrc;              // 下一条PC来源：00=PC+4，01=pcImm，10=rs1Imm
wire [2:0]  read_mem;           // 内存读模式（未使用，保留）
wire [2:0]  extOP;              // 立即数扩展模式
wire [4:0]  aluc;               // ALU操作码

// 寄存器堆数据
wire [31:0] read_rs1_data, read_rs2_data;

// 立即数
wire [31:0] imm_32;

// ALU输入（经过多路器）
wire [31:0] alu_a, alu_b;

// ALU输出
wire [31:0] alu_out;
wire        condition_branch;

// 写回数据（到寄存器堆）
wire [31:0] write_rd_data;

// 跳转地址计算
wire [31:0] pcImm;          // PC + 立即数偏移（用于分支/JAL）
wire [31:0] rs1Imm;         // rs1 + 立即数 & ~1（用于JALR）

// 常数4
wire [31:0] const4 = 32'd4;

// 内存写使能（将write_mem非零转换为单bit）
assign mem_w = (write_mem != 2'b00);

// 输出地址和数据
assign Addr_out = alu_out;
assign Data_out = read_rs2_data;
assign PC_out   = pc;

// ----------------------------------------------------------------------
// 跳转地址生成
// ----------------------------------------------------------------------
assign pcImm  = pc + imm_32;
assign rs1Imm = (read_rs1_data + imm_32) & ~32'b1;  // 最低位清零（JALR要求）

// ----------------------------------------------------------------------
// 模块实例化
// ----------------------------------------------------------------------

// 程序计数器 (PC)
pc PC_inst (
    .rst (reset),
    .clk (clk),
    .npc (npc),
    .pc  (pc)
);

// 指令译码器 (ID)
id ID_inst (
    .instr (inst_in),
    .opcode (opcode),
    .func3  (func3),
    .func7  (func7),
    .rd     (rd),
    .rs1    (rs1),
    .rs2    (rs2)
);

// 控制器 (Controller)
controller CONTROLLER_inst (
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
imm IMM_inst (
    .instr  (inst_in),
    .extOP  (extOP),
    .imm_32 (imm_32)
);

// 寄存器堆 (RF) —— 增加调试读端口
rf RF_inst (
    .rst            (reset),
    .clk            (clk),
    .write_reg      (write_reg),
    .rs1            (rs1),
    .rs2            (rs2),
    .target_reg     (rd),
    .write_rd_data  (write_rd_data),
    .read_rs1_data  (read_rs1_data),
    .read_rs2_data  (read_rs2_data),
    .reg_sel        (reg_sel),   // 调试选择
    .reg_data       (reg_data)   // 调试输出
);

// ALU输入A多路器（rs1 或 PC）
mux_2 MUX_ALU_A (
    .signal (rs1Data_EX_PC),
    .a      (read_rs1_data),
    .b      (pc),
    .out    (alu_a)
);

// ALU输入B多路器（rs2, imm32, 或 4）
mux_3 MUX_ALU_B (
    .signal (rs2Data_EX_imm32_4),
    .a      (read_rs2_data),
    .b      (imm_32),
    .c      (const4),
    .out    (alu_b)
);

// 算术逻辑单元 (ALU)
alu ALU_inst (
    .aluc (aluc),
    .a    (alu_a),
    .b    (alu_b),
    .out  (alu_out),
    .condition_branch (condition_branch)
);

// 写回数据多路器（ALU结果 或 内存数据）
mux_2 MUX_WB (
    .signal (aluOut_WB_memOut),
    .a      (alu_out),
    .b      (Data_in),    // 来自外部数据存储器
    .out    (write_rd_data)
);

// 下一条PC计算单元 (NPC)
npc NPC_inst (
    .PCSrc          (PCSrc),
    .condition_branch (condition_branch),
    .pc             (pc),
    .pcImm          (pcImm),
    .rs1Imm         (rs1Imm),
    .npc            (npc)
);

endmodule