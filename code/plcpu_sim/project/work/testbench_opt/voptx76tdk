library verilog;
use verilog.vl_types.all;
entity ex_me is
    port(
        clk             : in     vl_logic;
        rst             : in     vl_logic;
        flush           : in     vl_logic;
        ex_aluOut_WB_memOut: in     vl_logic;
        ex_writeReg     : in     vl_logic;
        ex_conditionBranch: in     vl_logic;
        ex_writeMem     : in     vl_logic_vector(1 downto 0);
        ex_PCSrc        : in     vl_logic_vector(1 downto 0);
        ex_readMem      : in     vl_logic_vector(2 downto 0);
        ex_rd           : in     vl_logic_vector(4 downto 0);
        ex_rs2          : in     vl_logic_vector(4 downto 0);
        ex_pcImm        : in     vl_logic_vector(31 downto 0);
        ex_rs1Imm       : in     vl_logic_vector(31 downto 0);
        ex_outAlu       : in     vl_logic_vector(31 downto 0);
        ex_rs2Data      : in     vl_logic_vector(31 downto 0);
        me_aluOut_WB_memOut: out    vl_logic;
        me_writeReg     : out    vl_logic;
        me_conditionBranch: out    vl_logic;
        me_writeMem     : out    vl_logic_vector(1 downto 0);
        me_PCSrc        : out    vl_logic_vector(1 downto 0);
        me_readMem      : out    vl_logic_vector(2 downto 0);
        me_rd           : out    vl_logic_vector(4 downto 0);
        me_rs2          : out    vl_logic_vector(4 downto 0);
        me_pcImm        : out    vl_logic_vector(31 downto 0);
        me_rs1Imm       : out    vl_logic_vector(31 downto 0);
        me_outAlu       : out    vl_logic_vector(31 downto 0);
        me_rs2Data      : out    vl_logic_vector(31 downto 0)
    );
end ex_me;
