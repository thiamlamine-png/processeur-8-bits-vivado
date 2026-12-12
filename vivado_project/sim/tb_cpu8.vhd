library ieee;
use ieee.std_logic_1164.all;
use work.cpu8_pkg.all;
use std.env.all;
use std.textio.all;

entity tb_cpu8 is
end entity tb_cpu8;

architecture test of tb_cpu8 is
    signal clk         : std_logic := '0';
    signal reset       : std_logic := '1';
    signal halted      : std_logic;
    signal pc_debug    : std_logic_vector(3 downto 0);
    signal ir_debug    : std_logic_vector(6 downto 0);
    signal acc_debug   : std_logic_vector(7 downto 0);
    signal alu_debug   : std_logic_vector(7 downto 0);
    signal ram8_debug  : std_logic_vector(7 downto 0);
    signal state_debug : std_logic_vector(1 downto 0);
begin
    clk <= not clk after 5 ns;

    dut : entity work.cpu8
        port map (
            clk         => clk,
            reset       => reset,
            halted      => halted,
            pc_debug    => pc_debug,
            ir_debug    => ir_debug,
            acc_debug   => acc_debug,
            alu_debug   => alu_debug,
            ram8_debug  => ram8_debug,
            state_debug => state_debug
        );

    stimulus : process
        file validation_file : text;
        variable validation_line : line;

        procedure log_result(constant result_text : in string) is
        begin
            file_open(validation_file, "cpu8_validation.txt", append_mode);
            write(validation_line, result_text);
            writeline(validation_file, validation_line);
            file_close(validation_file);
        end procedure;

        procedure fail_now(constant message_text : in string) is
        begin
            log_result("ECHEC: " & message_text);
            report message_text severity failure;
            finish(1);
        end procedure;
    begin
        file_open(validation_file, "cpu8_validation.txt", write_mode);
        write(validation_line, string'("SIMULATION_STARTED"));
        writeline(validation_file, validation_line);
        file_close(validation_file);

        reset <= '1';
        wait for 22 ns;
        reset <= '0';

        wait until state_debug = "00" and pc_debug = x"1";
        wait for 1 ns;
        if not (ir_debug = OP_LOAD & "0011" and acc_debug = x"0A") then
            fail_now("LOAD 3 incorrect: IR=" & to_hstring(ir_debug) &
                     " ACC=" & to_hstring(acc_debug));
            wait;
        end if;
        log_result("PASS LOAD 3: ACC=0x0A");
        report "PASS LOAD 3: ACC=0x0A" severity note;

        -- Verify each combinational ALU result before it is clocked into ACC.
        wait until state_debug = "10" and pc_debug = x"2";
        wait for 1 ns;
        if not (ir_debug = OP_ADD & "0100" and alu_debug = x"0F") then
            fail_now("UAL ADD 4 incorrect: IR=" & to_hstring(ir_debug) &
                     " ALU=" & to_hstring(alu_debug));
            wait;
        end if;
        log_result("PASS UAL ADD 4: resultat=0x0F");
        report "PASS UAL ADD 4: resultat=0x0F" severity note;
        wait until state_debug = "00" and pc_debug = x"2";
        wait for 1 ns;
        if acc_debug /= x"0F" then
            fail_now("ACC apres ADD 4 incorrect: ACC=" & to_hstring(acc_debug));
            wait;
        end if;
        log_result("PASS ADD 4: ACC=0x0F");
        report "PASS ADD 4: ACC=0x0F" severity note;

        wait until state_debug = "10" and pc_debug = x"3";
        wait for 1 ns;
        if not (ir_debug = OP_SUB & "0101" and alu_debug = x"0D") then
            fail_now("UAL SUB 5 incorrect: IR=" & to_hstring(ir_debug) &
                     " ALU=" & to_hstring(alu_debug));
            wait;
        end if;
        log_result("PASS UAL SUB 5: resultat=0x0D");
        report "PASS UAL SUB 5: resultat=0x0D" severity note;
        wait until state_debug = "00" and pc_debug = x"3";
        wait for 1 ns;
        if acc_debug /= x"0D" then
            fail_now("ACC apres SUB 5 incorrect: ACC=" & to_hstring(acc_debug));
            wait;
        end if;
        log_result("PASS SUB 5: ACC=0x0D");
        report "PASS SUB 5: ACC=0x0D" severity note;

        wait until state_debug = "10" and pc_debug = x"4";
        wait for 1 ns;
        if not (ir_debug = OP_AND & "0110" and alu_debug = x"05") then
            fail_now("UAL AND 6 incorrect: IR=" & to_hstring(ir_debug) &
                     " ALU=" & to_hstring(alu_debug));
            wait;
        end if;
        log_result("PASS UAL AND 6: resultat=0x05");
        report "PASS UAL AND 6: resultat=0x05" severity note;
        wait until state_debug = "00" and pc_debug = x"4";
        wait for 1 ns;
        if acc_debug /= x"05" then
            fail_now("ACC apres AND 6 incorrect: ACC=" & to_hstring(acc_debug));
            wait;
        end if;
        log_result("PASS AND 6: ACC=0x05");
        report "PASS AND 6: ACC=0x05" severity note;

        wait until state_debug = "10" and pc_debug = x"5";
        wait for 1 ns;
        if not (ir_debug = OP_OR & "0111" and alu_debug = x"07") then
            fail_now("UAL OR 7 incorrect: IR=" & to_hstring(ir_debug) &
                     " ALU=" & to_hstring(alu_debug));
            wait;
        end if;
        log_result("PASS UAL OR 7: resultat=0x07");
        report "PASS UAL OR 7: resultat=0x07" severity note;
        wait until state_debug = "00" and pc_debug = x"5";
        wait for 1 ns;
        if acc_debug /= x"07" then
            fail_now("ACC apres OR 7 incorrect: ACC=" & to_hstring(acc_debug));
            wait;
        end if;
        log_result("PASS OR 7: ACC=0x07");
        report "PASS OR 7: ACC=0x07" severity note;

        wait until state_debug = "00" and pc_debug = x"6";
        wait for 1 ns;
        if not (ir_debug = OP_STORE & "1000" and acc_debug = x"07" and ram8_debug = x"07") then
            fail_now("STORE 8 incorrect: ACC=" & to_hstring(acc_debug) &
                     " RAM[8]=" & to_hstring(ram8_debug));
            wait;
        end if;
        log_result("PASS STORE 8: RAM[8]=0x07");
        report "PASS STORE 8: RAM[8]=0x07" severity note;

        wait until halted = '1' for 500 ns;
        wait for 1 ns;
        if not (halted = '1' and state_debug = "11" and pc_debug = x"7" and
                ir_debug = OP_HALT & "0000" and acc_debug = x"07" and ram8_debug = x"07") then
            fail_now("HALT incorrect: PC=" & to_hstring(pc_debug) &
                     " IR=" & to_hstring(ir_debug) &
                     " ACC=" & to_hstring(acc_debug) &
                     " RAM[8]=" & to_hstring(ram8_debug));
            wait;
        end if;
        log_result("SUCCES: HALT atteint, ACC=0x07 et RAM[8]=0x07");
        report "SUCCES: HALT atteint, ACC=0x07 et RAM[8]=0x07" severity note;
        stop;
        wait;
    end process;
end architecture test;