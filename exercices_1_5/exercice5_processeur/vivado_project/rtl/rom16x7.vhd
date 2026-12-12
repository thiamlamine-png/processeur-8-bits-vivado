library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu8_pkg.all;

entity rom16x7 is
    port (
        address : in  std_logic_vector(3 downto 0);
        data    : out std_logic_vector(6 downto 0)
    );
end entity rom16x7;

architecture rtl of rom16x7 is
begin
    data <= PROGRAM_IMAGE(to_integer(unsigned(address)));
end architecture rtl;
