library verilog;
use verilog.vl_types.all;
entity controller is
    port(
        opcode          : in     vl_logic_vector(6 downto 0);
        func7           : in     vl_logic_vector(6 downto 0);
        func3           : in     vl_logic_vector(2 downto 0);
        aluOut_WB_memOut: out    vl_logic;
        rs1Data_EX_PC   : out    vl_logic;
        write_reg       : out    vl_logic;
        rs2Data_EX_imm32_4: out    vl_logic_vector(1 downto 0);
        write_mem       : out    vl_logic_vector(1 downto 0);
        PCSrc           : out    vl_logic_vector(1 downto 0);
        read_mem        : out    vl_logic_vector(2 downto 0);
        extOP           : out    vl_logic_vector(2 downto 0);
        aluc            : out    vl_logic_vector(4 downto 0)
    );
end controller;
