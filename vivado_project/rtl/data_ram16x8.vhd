library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu8_pkg.all;

entity data_ram16x8 is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        write_enable: in  std_logic;
        address     : in  std_logic_vector(3 downto 0);
        data_in     : in  std_logic_vector(7 downto 0);
        data_out    : out std_logic_vector(7 downto 0);
        debug_word8 : out std_logic_vector(7 downto 0)
    );
end entity data_ram16x8;

architecture rtl of data_ram16x8 is
    signal memory : data_mem_t := INITIAL_DATA_RAM;
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                memory <= INITIAL_DATA_RAM;
            elsif write_enable = '1' then
                memory(to_integer(unsigned(address))) <= data_in;
            end if;
        end if;
    end process;

    -- Lecture asynchrone: la donnée adressée est disponible pour l'UAL.
    data_out <= memory(to_integer(unsigned(address)));
    debug_word8 <= memory(8);
end architecture rtl;
