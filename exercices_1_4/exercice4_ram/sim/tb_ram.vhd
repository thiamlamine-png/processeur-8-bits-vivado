library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;
use std.textio.all;

entity tb_ram is
end entity tb_ram;

architecture test of tb_ram is
    signal clk : std_logic := '0';
    signal we : std_logic := '0';
    signal address : std_logic_vector(3 downto 0) := (others => '0');
    signal data_in, data_out : std_logic_vector(7 downto 0) := (others => '0');
    signal address32 : std_logic_vector(4 downto 0) := (others => '0');
    signal data_in32, data_out32 : std_logic_vector(15 downto 0) := (others => '0');
    signal we32 : std_logic := '0';
begin
    clk <= not clk after 5 ns;

    dut : entity work.ram16x8
        port map (clk => clk, we => we, address => address,
                  data_in => data_in, data_out => data_out);
    extension : entity work.ram32x16
        port map (clk => clk, we => we32, address => address32,
                  data_in => data_in32, data_out => data_out32);

    stimulus : process
        file result_file : text;
        variable result_line : line;

        procedure log_result(constant message_text : in string) is
        begin
            file_open(result_file, "ex4_validation.txt", append_mode);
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

        procedure write_word(constant addr : in integer; constant value : in std_logic_vector(7 downto 0)) is
        begin
            address <= std_logic_vector(to_unsigned(addr, address'length));
            data_in <= value;
            we <= '1';
            wait until rising_edge(clk);
            wait for 1 ns;
            we <= '0';
        end procedure;

        procedure check_word(constant addr : in integer; constant expected : in std_logic_vector(7 downto 0)) is
        begin
            address <= std_logic_vector(to_unsigned(addr, address'length));
            we <= '0';
            wait for 1 ns;
            if data_out /= expected then
                fail_now("RAM16x8 adresse " & integer'image(addr) &
                         " attendu=" & to_hstring(expected) &
                         " lu=" & to_hstring(data_out));
            end if;
        end procedure;
    begin
        file_open(result_file, "ex4_validation.txt", write_mode);
        write(result_line, string'("SIMULATION_STARTED"));
        writeline(result_file, result_line);
        file_close(result_file);

        write_word(3, x"A5");
        write_word(7, x"3C");
        write_word(2, x"81");
        write_word(15, x"5A");

        check_word(3, x"A5");
        check_word(7, x"3C");
        check_word(2, x"81");
        check_word(15, x"5A");

        -- WE=0 must preserve address 3 even when DATA_IN changes.
        address <= x"3";
        data_in <= x"00";
        we <= '0';
        wait until rising_edge(clk);
        wait for 1 ns;
        if data_out /= x"A5" then
            fail_now("WE=0 a modifie la memoire");
        end if;
        log_result("PASS RAM16x8: ecritures/lectures aux adresses 3, 7, 2 et 15");
        log_result("PASS RAM16x8: WE=0 conserve la donnee");

        -- Verify the requested 32 x 16 extension at its last address.
        address32 <= "11111";
        data_in32 <= x"BEEF";
        we32 <= '1';
        wait until rising_edge(clk);
        wait for 1 ns;
        we32 <= '0';
        wait for 1 ns;
        if data_out32 /= x"BEEF" then
            fail_now("Extension RAM32x16 incorrecte a l'adresse 31");
        end if;
        log_result("PASS EXTENSION RAM32x16: adresse 31 = 0xBEEF");
        log_result("SUCCES: exercice 4 valide");
        report "SUCCES: exercice 4 valide" severity note;
        finish;
        wait;
    end process;
end architecture test;
