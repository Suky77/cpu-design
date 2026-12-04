library verilog;
use verilog.vl_types.all;
entity npc is
    port(
        PCSrc           : in     vl_logic_vector(1 downto 0);
        condition_branch: in     vl_logic;
        pc              : in     vl_logic_vector(31 downto 0);
        pcImm           : in     vl_logic_vector(31 downto 0);
        rs1Imm          : in     vl_logic_vector(31 downto 0);
        npc             : out    vl_logic_vector(31 downto 0);
        flush           : out    vl_logic
    );
end npc;
