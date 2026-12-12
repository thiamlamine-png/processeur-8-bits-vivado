library ieee;
use ieee.std_logic_1164.all;
use work.cpu8_pkg.all;

entity cpu8 is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        halted       : out std_logic;
        pc_debug     : out std_logic_vector(3 downto 0);
        ir_debug     : out std_logic_vector(6 downto 0);
        acc_debug    : out std_logic_vector(7 downto 0);
        alu_debug    : out std_logic_vector(7 downto 0);
        ram8_debug   : out std_logic_vector(7 downto 0);
        state_debug  : out std_logic_vector(1 downto 0)
    );
end entity cpu8;

architecture structural of cpu8 is
    signal pc_address   : std_logic_vector(3 downto 0);
    signal rom_data     : std_logic_vector(6 downto 0);
    signal instruction  : std_logic_vector(6 downto 0);
    signal ram_data     : std_logic_vector(7 downto 0);
    signal acc_data     : std_logic_vector(7 downto 0);
    signal acc_value    : std_logic_vector(7 downto 0);
    signal alu_result   : std_logic_vector(7 downto 0);
    signal pc_increment : std_logic;
    signal pc_load      : std_logic;
    signal ir_load      : std_logic;
    signal acc_load     : std_logic;
    signal ram_write    : std_logic;
begin
    program_counter : entity work.pc4
        port map (
            clk       => clk,
            reset     => reset,
            increment => pc_increment,
            load      => pc_load,
            target    => instruction(3 downto 0),
            address   => pc_address
        );

    program_memory : entity work.rom16x7
        port map (
            address => pc_address,
            data    => rom_data
        );

    instruction_register : entity work.ir7
        port map (
            clk      => clk,
            reset    => reset,
            load     => ir_load,
            data_in  => rom_data,
            data_out => instruction
        );

    data_memory : entity work.data_ram16x8
        port map (
            clk          => clk,
            reset        => reset,
            write_enable => ram_write,
            address      => instruction(3 downto 0),
            data_in      => acc_value,
            data_out     => ram_data,
            debug_word8  => ram8_debug
        );

    arithmetic_logic_unit : entity work.alu8
        port map (
            operand_a => acc_value,
            operand_b => ram_data,
            opcode    => instruction(6 downto 4),
            result    => alu_result
        );

    accumulator : entity work.accumulator8
        port map (
            clk      => clk,
            reset    => reset,
            load     => acc_load,
            data_in  => acc_data,
            data_out => acc_value
        );

    control : entity work.control_unit
        port map (
            clk         => clk,
            reset       => reset,
            opcode      => instruction(6 downto 4),
            pc_increment=> pc_increment,
            pc_load     => pc_load,
            ir_load     => ir_load,
            acc_load    => acc_load,
            ram_write   => ram_write,
            halted      => halted,
            state_debug => state_debug
        );

    -- LOAD prend directement la sortie de RAM; les autres résultats viennent de l'UAL.
    acc_data <= ram_data when instruction(6 downto 4) = OP_LOAD else alu_result;

    pc_debug  <= pc_address;
    ir_debug  <= instruction;
    acc_debug <= acc_value;
    alu_debug <= alu_result;
end architecture structural;
