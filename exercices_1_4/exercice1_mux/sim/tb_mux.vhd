library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use std.textio.all;

entity tb_mux is
end entity tb_mux;

architecture test of tb_mux is
    signal data4 : std_logic_vector(3 downto 0) := (others => '0');
    signal sel4  : std_logic_vector(1 downto 0) := (others => '0');
    signal y4    : std_logic;
    signal data8 : std_logic_vector(7 downto 0) := x"A5";
    signal sel8  : std_logic_vector(2 downto 0) := (others => '0');
    signal y8    : std_logic;
begin
    dut4 : entity work.mux4x1
        port map (data_in => data4, sel => sel4, y => y4);

    dut8 : entity work.mux8x1
        port map (data_in => data8, sel => sel8, y => y8);

    stimulus : process
        file result_file : text;
        variable result_line : line;
        variable expected : std_logic;

        procedure log_result(constant message_text : in string) is
        begin
            file_open(result_file, "ex1_validation.txt", append_mode);
            write(result_line, message_text);
            writeline(result_file, result_line);
            file_close(result_file);
        end procedure;

        procedure fail_now(constant message_text : in string) is
        begin
            log_result("ECHEC: " & message_text);
            report message_text severity failure;
            finish(1);
            wait;
        end procedure;
    begin
        file_open(result_file, "ex1_validation.txt", write_mode);
        write(result_line, string'("SIMULATION_STARTED"));
        writeline(result_file, result_line);
        file_close(result_file);

        -- Exhaust all 16 input words and the four selection codes.
        for d in 0 to 15 loop
            data4 <= std_logic_vector(to_unsigned(d, data4'length));
            for s in 0 to 3 loop
                sel4 <= std_logic_vector(to_unsigned(s, sel4'length));
                wait for 1 ns;
                expected := data4(s);
                if y4 /= expected then
                    fail_now("MUX4 data=" & to_hstring(data4) &
                             " sel=" & to_hstring(sel4) &
                             " y=" & std_logic'image(y4));
                end if;
            end loop;
        end loop;
        log_result("PASS MUX4: 64 combinaisons data/selection");
        report "PASS MUX4: 64 combinaisons data/selection" severity note;

        -- The 8:1 extension is checked for all eight selector values.
        for s in 0 to 7 loop
            sel8 <= std_logic_vector(to_unsigned(s, sel8'length));
            wait for 1 ns;
            expected := data8(s);
            if y8 /= expected then
                fail_now("MUX8 sel=" & to_hstring(sel8) &
                         " y=" & std_logic'image(y8));
            end if;
        end loop;
        log_result("PASS MUX8: les 8 selections sont verifiees");
        log_result("SUCCES: exercice 1 valide");
        report "SUCCES: exercice 1 valide" severity note;
        finish;
        wait;
    end process;
end architecture test;
