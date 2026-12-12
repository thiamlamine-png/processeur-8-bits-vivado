library ieee;
use ieee.std_logic_1164.all;
use work.cpu8_pkg.all;

entity control_unit is
    port (
        clk           : in  std_logic;
        reset         : in  std_logic;
        opcode        : in  opcode_t;
        pc_increment  : out std_logic;
        pc_load       : out std_logic;
        ir_load       : out std_logic;
        acc_load      : out std_logic;
        ram_write     : out std_logic;
        halted        : out std_logic;
        state_debug   : out std_logic_vector(1 downto 0)
    );
end entity control_unit;

architecture rtl of control_unit is
    type state_t is (FETCH, DECODE, EXECUTE, STOPPED);
    signal state : state_t := FETCH;
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= FETCH;
            else
                case state is
                    when FETCH =>
                        state <= DECODE;
                    when DECODE =>
                        state <= EXECUTE;
                    when EXECUTE =>
                        if opcode = OP_HALT then
                            state <= STOPPED;
                        else
                            state <= FETCH;
                        end if;
                    when STOPPED =>
                        state <= STOPPED;
                end case;
            end if;
        end if;
    end process;

    process (all)
    begin
        pc_increment <= '0';
        pc_load      <= '0';
        ir_load      <= '0';
        acc_load     <= '0';
        ram_write    <= '0';

        case state is
            when FETCH =>
                ir_load      <= '1';
                pc_increment <= '1';
            when EXECUTE =>
                case opcode is
                    when OP_LOAD | OP_ADD | OP_SUB | OP_AND | OP_OR =>
                        acc_load <= '1';
                    when OP_STORE =>
                        ram_write <= '1';
                    when OP_JMP =>
                        pc_load <= '1';
                    when others =>
                        null;
                end case;
            when others =>
                null;
        end case;
    end process;

    halted <= '1' when state = STOPPED else '0';

    with state select state_debug <=
        "00" when FETCH,
        "01" when DECODE,
        "10" when EXECUTE,
        "11" when STOPPED;
end architecture rtl;
