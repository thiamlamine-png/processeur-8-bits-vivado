library ieee;
use ieee.std_logic_1164.all;

entity ripple_carry_adder4 is
    port (
        a           : in  std_logic_vector(3 downto 0);
        b           : in  std_logic_vector(3 downto 0);
        cin         : in  std_logic;
        s           : out std_logic_vector(3 downto 0);
        cout        : out std_logic;
        carry_debug : out std_logic_vector(3 downto 0)
    );
end entity ripple_carry_adder4;

architecture structural of ripple_carry_adder4 is
    signal carry : std_logic_vector(4 downto 0);
begin
    carry(0) <= cin;
    cout <= carry(4);
    carry_debug <= carry(4 downto 1);

    add_bit : for i in 0 to 3 generate
        bit_adder : entity work.full_adder
            port map (
                a => a(i), b => b(i), cin => carry(i),
                s => s(i), cout => carry(i + 1)
            );
    end generate add_bit;
end architecture structural;
