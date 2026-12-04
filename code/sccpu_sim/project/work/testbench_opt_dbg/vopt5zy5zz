library verilog;
use verilog.vl_types.all;
entity rf is
    port(
        rst             : in     vl_logic;
        clk             : in     vl_logic;
        write_reg       : in     vl_logic;
        rs1             : in     vl_logic_vector(4 downto 0);
        rs2             : in     vl_logic_vector(4 downto 0);
        target_reg      : in     vl_logic_vector(4 downto 0);
        write_rd_data   : in     vl_logic_vector(31 downto 0);
        read_rs1_data   : out    vl_logic_vector(31 downto 0);
        read_rs2_data   : out    vl_logic_vector(31 downto 0)
    );
end rf;
