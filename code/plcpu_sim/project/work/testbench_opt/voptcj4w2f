library verilog;
use verilog.vl_types.all;
entity forwarding is
    port(
        me_writeReg     : in     vl_logic;
        wb_writeReg     : in     vl_logic;
        ex_rs1          : in     vl_logic_vector(4 downto 0);
        ex_rs2          : in     vl_logic_vector(4 downto 0);
        me_rs2          : in     vl_logic_vector(4 downto 0);
        me_rd           : in     vl_logic_vector(4 downto 0);
        wb_rd           : in     vl_logic_vector(4 downto 0);
        ex_forwardA     : out    vl_logic_vector(1 downto 0);
        ex_forwardB     : out    vl_logic_vector(1 downto 0);
        me_forwardC     : out    vl_logic
    );
end forwarding;
