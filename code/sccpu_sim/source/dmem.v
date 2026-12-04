module dmem(
    input clk, rst, 
    input [1: 0] write_mem, 
    input [2: 0] read_mem,
    input [31: 0] address, write_data,

    output reg [31: 0] out_mem
);

reg [7: 0] RAM [1023: 0];

wire [9: 0] addr = address[9: 0]; // 截断地址为 10 位，避免越界

integer i;

initial begin
    for (i = 0; i < 1024; i = i + 1) begin
        RAM[i] = 8'b0;
    end
end

always @(*) begin
    case (read_mem[1: 0])
        2'b00:begin
            out_mem = 32'b0;
        end
        2'b01:begin
            out_mem = {RAM[addr + 3], RAM[addr + 2], RAM[addr + 1], RAM[addr]};
        end
        2'b10:begin
            if(read_mem[2]) out_mem = {{16{RAM[addr + 1][7]}}, RAM[addr + 1], RAM[addr]};
            else out_mem = {16'b0, RAM[addr + 1], RAM[addr]};
        end
        2'b11:begin
            if(read_mem[2]) out_mem = {{24{RAM[addr][7]}}, RAM[addr]};
            else out_mem = {24'b0, RAM[addr]};
        end 
        default:begin
            out_mem = 32'b0;
        end
    endcase
end

always @(posedge clk) begin
    case (write_mem)
        2'b01:begin
            RAM[addr + 3] <= write_data[31: 24];
            RAM[addr + 2] <= write_data[23: 16];
            RAM[addr + 1] <= write_data[15: 8];
            RAM[addr] <= write_data[7: 0];
        end
        2'b10:begin
            RAM[addr + 1] <= write_data[15: 8];
            RAM[addr] <= write_data[7: 0];
        end
        2'b11:begin
            RAM[addr] <= write_data[7: 0];
        end 
        default: begin
            
        end
    endcase
end
endmodule