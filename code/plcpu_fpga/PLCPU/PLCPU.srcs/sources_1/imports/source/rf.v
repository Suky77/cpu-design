module rf(
    input rst, clk, write_reg,
    input [4: 0] rs1, rs2, target_reg,
    input [31: 0] write_rd_data,
    input [4:0] reg_sel,           // 调试：要读取的寄存器编号
    
    output reg [31: 0] read_rs1_data, read_rs2_data,
    output reg [31: 0] reg_data     // 调试：读出的寄存器数�?
);

reg [31:0] regs[31:0];
integer i;

// 异步复位：rst=1 时清零所有寄存器（高有效复位�?
always @(posedge clk or posedge rst) begin
    if (rst) begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] <= 32'b0;
    end else if (write_reg && (target_reg != 5'h0)) begin
        regs[target_reg] <= write_rd_data;
    end
end

// 读端�?1（支持写转发�?
always @(*) begin
    if (rs1 == 5'h0)
        read_rs1_data = 32'b0;
    else if (write_reg && (rs1 == target_reg))
        read_rs1_data = write_rd_data;
    else
        read_rs1_data = regs[rs1];
end

// 读端�?2（支持写转发�?
always @(*) begin
    if (rs2 == 5'h0)
        read_rs2_data = 32'b0;
    else if (write_reg && (rs2 == target_reg))
        read_rs2_data = write_rd_data;
    else
        read_rs2_data = regs[rs2];
end

// 调试读端口（支持写转发）
always @(*) begin
    if (reg_sel == 5'h0)
        reg_data = 32'b0;
    else if (write_reg && (reg_sel == target_reg))
        reg_data = write_rd_data;
    else
        reg_data = regs[reg_sel];
end

endmodule