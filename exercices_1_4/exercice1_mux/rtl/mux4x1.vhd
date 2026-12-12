library ieee;
use ieee.std_logic_1164.all;

entity mux4x1 is
    port (
        data_in : in  std_logic_vector(3 downto 0);
        sel     : in  std_logic_vector(1 downto 0);
        y       : out std_logic
    );
end entity mux4x1;

architecture rtl of mux4x1 is
begin
    with sel select
        y <= data_in(0) when "00",
             data_in(1) when "01",
             data_in(2) when "10",
             data_in(3) when "11",
             '0'        when others;
end architecture rtl;
