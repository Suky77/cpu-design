library verilog;
use verilog.vl_types.all;
entity dmem is
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        write_mem       : in     vl_logic_vector(1 downto 0);
        read_mem        : in     vl_logic_vector(2 downto 0);
        address         : in     vl_logic_vector(31 downto 0);
        write_data      : in     vl_logic_vector(31 downto 0);
        out_mem         : out    vl_logic_vector(31 downto 0)
    );
end dmem;
