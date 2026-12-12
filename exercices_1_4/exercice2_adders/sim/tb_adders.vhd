library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use std.textio.all;

entity tb_adders is
end entity tb_adders;

architecture test of tb_adders is
    signal fa_a, fa_b, fa_cin, fa_s, fa_cout : std_logic := '0';
    signal a4, b4 : std_logic_vector(3 downto 0) := (others => '0');
    signal cin4, cout4 : std_logic := '0';
    signal s4, carry_debug : std_logic_vector(3 downto 0);

    function bit_value(n : integer) return std_logic is
    begin
        if n = 0 then return '0'; else return '1'; end if;
    end function;
begin
    fa : entity work.full_adder
        port map (a => fa_a, b => fa_b, cin => fa_cin, s => fa_s, cout => fa_cout);

    rca : entity work.ripple_carry_adder4
        port map (a => a4, b => b4, cin => cin4, s => s4,
                  cout => cout4, carry_debug => carry_debug);

    stimulus : process
        file result_file : text;
        variable result_line : line;
        variable total : integer;

        procedure log_result(constant message_text : in string) is
        begin
            file_open(result_file, "ex2_validation.txt", append_mode);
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

        procedure check_rca(constant av, bv, cv : in integer) is
            variable expected_total : integer;
        begin
            a4 <= std_logic_vector(to_unsigned(av, 4));
            b4 <= std_logic_vector(to_unsigned(bv, 4));
            cin4 <= bit_value(cv);
            wait for 1 ns;
            expected_total := av + bv + cv;
            if to_integer(unsigned(s4)) /= (expected_total mod 16) or
               cout4 /= bit_value(expected_total / 16) then
                fail_now("RCA incorrect pour " & integer'image(av) & " + " &
                         integer'image(bv) & " + Cin=" & integer'image(cv));
            end if;
        end procedure;
    begin
        file_open(result_file, "ex2_validation.txt", write_mode);
        write(result_line, string'("SIMULATION_STARTED"));
        writeline(result_file, result_line);
        file_close(result_file);

        -- Exhaust all 8 input combinations of a full adder.
        for code in 0 to 7 loop
            fa_a <= bit_value((code / 4) mod 2);
            fa_b <= bit_value((code / 2) mod 2);
            fa_cin <= bit_value(code mod 2);
            wait for 1 ns;
            total := ((code / 4) mod 2) + ((code / 2) mod 2) + (code mod 2);
            if fa_s /= bit_value(total mod 2) or fa_cout /= bit_value(total / 2) then
                fail_now("Additionneur complet incorrect pour le cas " & integer'image(code));
            end if;
        end loop;
        log_result("PASS ADDITIONNEUR COMPLET: 8 combinaisons");

        -- Carry propagation through three stages and through all four stages.
        check_rca(7, 1, 0);   -- 0111 + 0001 = 1000
        check_rca(15, 1, 0);  -- 1111 + 0001 = 1_0000
        check_rca(10, 5, 0);  -- 1010 + 0101 = 1111
        check_rca(15, 15, 0); -- 1111 + 1111 = 1_1110
        check_rca(6, 9, 1);   -- 0110 + 1001 + 1 = 1_0000
        log_result("PASS RIPPLE 4 BITS: 5 couples, propagation verifiee");
        log_result("SUCCES: exercice 2 valide");
        report "SUCCES: exercice 2 valide" severity note;
        finish;
        wait;
    end process;
end architecture test;
