library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pc4 is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        increment : in  std_logic;
        load      : in  std_logic;
        target    : in  std_logic_vector(3 downto 0);
        address   : out std_logic_vector(3 downto 0)
    );
end entity pc4;

architecture rtl of pc4 is
    signal pc_reg : unsigned(3 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc_reg <= (others => '0');
            elsif load = '1' then
                pc_reg <= unsigned(target);
            elsif increment = '1' then
                pc_reg <= pc_reg + 1;
            end if;
        end if;
    end process;

    address <= std_logic_vector(pc_reg);
end architecture rtl;
