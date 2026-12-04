module rf(
    input rst, clk, write_reg,
    input [4: 0] rs1, rs2, target_reg, reg_sel,
    input [31: 0] write_rd_data,

    output reg [31: 0] read_rs1_data, read_rs2_data, reg_data
);

reg [31: 0] regs[31: 0];
integer i;

always @(posedge clk) begin
    if(write_reg && target_reg != 5'h0) begin
        regs[target_reg] <= write_rd_data;
    end
end

initial begin
    for (i = 0; i < 32; i = i + 1) begin
        regs[i] = 32'd0;
    end
    regs[5'd2] = 32'd0;
end

always @(*) begin
    if(rs1 == 5'h0)
        read_rs1_data = 32'h0;
    else
        read_rs1_data = regs[rs1];
end

always @(*) begin
    if(rs2 == 5'h0)
        read_rs2_data = 32'h0;
    else
        read_rs2_data = regs[rs2];
end

always @(*) begin
    if(reg_sel == 5'd0)
        reg_data = 32'd0;
    else
        reg_data = regs[reg_sel];
end

endmodule