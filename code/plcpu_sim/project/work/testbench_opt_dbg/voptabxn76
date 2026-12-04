library verilog;
use verilog.vl_types.all;
entity me_wb is
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        me_aluOut_WB_memOut: in     vl_logic;
        me_writeReg     : in     vl_logic;
        me_rd           : in     vl_logic_vector(4 downto 0);
        me_outMem       : in     vl_logic_vector(31 downto 0);
        me_outAlu       : in     vl_logic_vector(31 downto 0);
        wb_aluOut_WB_memOut: out    vl_logic;
        wb_writeReg     : out    vl_logic;
        wb_rd           : out    vl_logic_vector(4 downto 0);
        wb_outMem       : out    vl_logic_vector(31 downto 0);
        wb_outAlu       : out    vl_logic_vector(31 downto 0)
    );
end me_wb;
