// Instruction Decode
module id(
    input [31: 0] instr,

    output [6: 0] opcode,
    output [2: 0] func3,
    output [6: 0] func7,
    output [4: 0] rd, rs1, rs2
);

assign  opcode  = instr[6:0];
assign rs1 = (opcode == 7'b0110111) ? 5'b00000 : instr[19:15];
assign  rs2 = instr[24:20];
assign  rd  = instr[11:7];
assign  func3  = instr[14:12];
assign  func7  = instr[31:25];

endmodule;