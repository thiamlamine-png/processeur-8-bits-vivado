library ieee;
use ieee.std_logic_1164.all;

package cpu8_pkg is
    subtype opcode_t is std_logic_vector(2 downto 0);

    constant OP_LOAD  : opcode_t := "000";
    constant OP_ADD   : opcode_t := "001";
    constant OP_SUB   : opcode_t := "010";
    constant OP_AND   : opcode_t := "011";
    constant OP_OR    : opcode_t := "100";
    constant OP_STORE : opcode_t := "101";
    constant OP_JMP   : opcode_t := "110";
    constant OP_HALT  : opcode_t := "111";

    type instruction_mem_t is array (0 to 15) of std_logic_vector(6 downto 0);
    constant PROGRAM_IMAGE : instruction_mem_t := (
        0 => OP_LOAD  & "0011", -- LOAD 3
        1 => OP_ADD   & "0100", -- ADD 4
        2 => OP_SUB   & "0101", -- SUB 5
        3 => OP_AND   & "0110", -- AND 6
        4 => OP_OR    & "0111", -- OR 7
        5 => OP_STORE & "1000", -- STORE 8
        6 => OP_HALT  & "0000", -- HALT
        others => (others => '0')
    );

    type data_mem_t is array (0 to 15) of std_logic_vector(7 downto 0);
    constant INITIAL_DATA_RAM : data_mem_t := (
        3 => x"0A",
        4 => x"05",
        5 => x"02",
        6 => x"07",
        7 => x"03",
        others => x"00"
    );
end package cpu8_pkg;
