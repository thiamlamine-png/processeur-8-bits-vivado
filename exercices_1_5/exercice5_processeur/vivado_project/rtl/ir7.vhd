library ieee;
use ieee.std_logic_1164.all;

entity ir7 is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        load      : in  std_logic;
        data_in   : in  std_logic_vector(6 downto 0);
        data_out  : out std_logic_vector(6 downto 0)
    );
end entity ir7;

architecture rtl of ir7 is
    signal ir_reg : std_logic_vector(6 downto 0) := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                ir_reg <= (others => '0');
            elsif load = '1' then
                ir_reg <= data_in;
            end if;
        end if;
    end process;

    data_out <= ir_reg;
end architecture rtl;
