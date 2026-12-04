// data memory   always begin
module dm(clk, we, a, wd, rd);
  input         clk;
  input         we;
  input  [8:2]  a;
  input  [31:0] wd;
  output [31:0] rd;

  reg  [31:0]   RAM[127:0];
  wire [31:0]   addr;

  assign addr = a << 2;

  assign rd = RAM[addr[8:2]];

  always @(posedge clk)
    if (we) begin
      RAM[addr[8:2]] <= wd;
      $display("M[%03d]\t= 0x%08h", addr, wd);
    end

endmodule