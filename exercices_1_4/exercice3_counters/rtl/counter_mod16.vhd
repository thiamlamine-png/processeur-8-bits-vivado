library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_mod16 is
    port (
        clk   : in  std_logic;
        reset : in  std_logic;
        count : out std_logic_vector(3 downto 0)
    );
end entity counter_mod16;

architecture rtl of counter_mod16 is
    signal value : unsigned(3 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then value <= (others => '0');
            else value <= value + 1;
            end if;
        end if;
    end process;

    count <= std_logic_vector(value);
end architecture rtl;
