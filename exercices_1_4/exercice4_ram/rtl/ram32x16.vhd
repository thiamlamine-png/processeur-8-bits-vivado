library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram32x16 is
    port (
        clk      : in  std_logic;
        we       : in  std_logic;
        address  : in  std_logic_vector(4 downto 0);
        data_in  : in  std_logic_vector(15 downto 0);
        data_out : out std_logic_vector(15 downto 0)
    );
end entity ram32x16;

architecture rtl of ram32x16 is
    type memory_t is array (0 to 31) of std_logic_vector(15 downto 0);
    signal memory : memory_t := (others => (others => '0'));
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                memory(to_integer(unsigned(address))) <= data_in;
            end if;
        end if;
    end process;

    data_out <= memory(to_integer(unsigned(address)));
end architecture rtl;
