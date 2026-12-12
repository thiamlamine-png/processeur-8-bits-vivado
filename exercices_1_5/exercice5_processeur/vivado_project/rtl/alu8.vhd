library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.cpu8_pkg.all;

entity alu8 is
    port (
        operand_a : in  std_logic_vector(7 downto 0);
        operand_b : in  std_logic_vector(7 downto 0);
        opcode    : in  opcode_t;
        result    : out std_logic_vector(7 downto 0)
    );
end entity alu8;

architecture rtl of alu8 is
begin
    process (all)
    begin
        result <= operand_a;
        case opcode is
            when OP_LOAD =>
                result <= operand_b;
            when OP_ADD =>
                result <= std_logic_vector(unsigned(operand_a) + unsigned(operand_b));
            when OP_SUB =>
                result <= std_logic_vector(unsigned(operand_a) - unsigned(operand_b));
            when OP_AND =>
                result <= operand_a and operand_b;
            when OP_OR =>
                result <= operand_a or operand_b;
            when others =>
                result <= operand_a;
        end case;
    end process;
end architecture rtl;
