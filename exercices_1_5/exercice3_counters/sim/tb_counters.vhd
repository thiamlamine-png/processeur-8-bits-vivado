library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use std.textio.all;

entity tb_counters is
end entity tb_counters;

architecture test of tb_counters is
    signal clk : std_logic := '0';
    signal reset : std_logic := '1';
    signal count16, count10 : std_logic_vector(3 downto 0);
begin
    clk <= not clk after 5 ns;

    dut16 : entity work.counter_mod16
        port map (clk => clk, reset => reset, count => count16);
    dut10 : entity work.counter_mod10
        port map (clk => clk, reset => reset, count => count10);

    stimulus : process
        file result_file : text;
        variable result_line : line;
        variable expected16 : integer := 0;
        variable expected10 : integer := 0;

        procedure log_result(constant message_text : in string) is
        begin
            file_open(result_file, "ex3_validation.txt", append_mode);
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
        file_open(result_file, "ex3_validation.txt", write_mode);
        write(result_line, string'("SIMULATION_STARTED"));
        writeline(result_file, result_line);
        file_close(result_file);

        -- Synchronous reset is checked on a rising edge.
        reset <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        if count16 /= x"0" or count10 /= x"0" then
            fail_now("Remise a zero synchrone incorrecte");
        end if;
        reset <= '0';

        -- 21 clock periods verify the complete modulo-16 sequence and modulo-10 wrap.
        for cycle in 1 to 21 loop
            wait until rising_edge(clk);
            wait for 1 ns;
            expected16 := (expected16 + 1) mod 16;
            expected10 := (expected10 + 1) mod 10;
            if to_integer(unsigned(count16)) /= expected16 then
                fail_now("Compteur modulo 16 incorrect au cycle " & integer'image(cycle));
            end if;
            if to_integer(unsigned(count10)) /= expected10 then
                fail_now("Compteur modulo 10 incorrect au cycle " & integer'image(cycle));
            end if;
        end loop;
        log_result("PASS COMPTEUR MOD16: sequence testee sur 21 periodes");
        log_result("PASS COMPTEUR MOD10: retour a zero verifie");

        -- Assert reset between edges; the count changes only on the next rising edge.
        reset <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        if count16 /= x"0" or count10 /= x"0" then
            fail_now("Reset synchrone pendant le comptage incorrect");
        end if;
        reset <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        if count16 /= x"1" or count10 /= x"1" then
            fail_now("Le comptage ne reprend pas apres le reset");
        end if;

        log_result("PASS RESET SYNCHRONE: retour a zero puis reprise");
        log_result("SUCCES: exercice 3 valide");
        report "SUCCES: exercice 3 valide" severity note;
        finish;
        wait;
    end process;
end architecture test;
