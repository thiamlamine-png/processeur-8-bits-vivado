library ieee;
use ieee.std_logic_1164.all;

entity full_adder is
    port (
        a    : in  std_logic;
        b    : in  std_logic;
        cin  : in  std_logic;
        s    : out std_logic;
        cout : out std_logic
    );
end entity full_adder;

architecture rtl of full_adder is
    signal axorb : std_logic;
begin
    axorb <= a xor b;
    s <= axorb xor cin;
    cout <= (a and b) or (axorb and cin);
end architecture rtl;
