library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.std_logic_textio.all;
use std.textio.all; 
use work.CPU_CONSTANTS.all;
use work.TB_EXPECTED.all; 

entity CPU_TB is
end CPU_TB;

architecture Behavioral of CPU_TB is

    component CPU_ROM_Wrapper is
        Port (
            clk         : in std_logic;
            rst         : in std_logic;
            input_data  : in std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
            output_data : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
        );
    end component;

    constant CLK_PERIOD  : time := 10 ns;
    
    signal clk : std_logic := '0';
    signal rst : std_logic := '0';

    signal input_data  : std_logic_vector(NUM_BITS_INPUT - 1 downto 0)  := (others => '0');
    signal output_data : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0) := (others => '0');

    signal test_completed : boolean := false;

    -- Counts clock cycles from first FETCH state (after the reset phase has ended)
    signal cycle_counter  : natural := 0;

    signal num_tests_passed : natural := 0;
    signal num_tests_failed : natural := 0; 

begin

    -- Instantiate the CPU
    DUT: CPU_ROM_Wrapper
        port map (
            clk => clk,
            rst => rst,
            input_data => input_data,
            output_data => output_data
        );

    clk <= not clk after CLK_PERIOD / 2 when not test_completed else '0';

    -- Cycle Counter
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                cycle_counter <= 0;
            else 
                cycle_counter <= cycle_counter + 1;
            end if;
        end if;
    end process;

    -- Stimulus Process applying inputs
    stimuli: process
        variable report_line : line;
    begin
        -- 1. Reset
        rst <= '1';
        wait for clk_period * 2;
        wait until rising_edge(clk);
        rst <= '0';

        write(report_line, string'("=== TEST STARTED ==="));
        writeline(output, report_line);
        write(report_line, string'("Clock period: "));
        write(report_line, CLK_PERIOD);
        writeline(output, report_line);
        write(report_line, string'(""));
        writeline(output, report_line);

        -- Apply inputs from generated package
        for i in INPUT_STIMULI'range loop
            -- Wait until target cycle
            wait until cycle_counter = INPUT_STIMULI(i).cycle;
            
            -- Apply input
            input_data <= INPUT_STIMULI(i).value;
            
            write(report_line, string'("Cycle "));
            write(report_line, cycle_counter);
            write(report_line, string'(": Applied input = 0x"));
            hwrite(report_line, INPUT_STIMULI(i).value);
            writeline(output, report_line);
        end loop;

        wait;
    end process;

    -- Output checker process
    checker: process
        variable report_line  : line;
        variable check_passed : boolean;
    begin
        -- Wait for reset to complete
        wait until rst = '0';
        wait for CLK_PERIOD;
        
        write(report_line, string'("=== OUTPUT CHECKS ==="));
        writeline(output, report_line);
        
        -- Check outputs at requested cycles
        for i in OUTPUT_CHECKS'range loop
            wait until cycle_counter = OUTPUT_CHECKS(i).cycle;
            
            -- Small delay to ensure output is stable
            wait for 1 ns;
            
            -- Check output
            check_passed := (output_data = OUTPUT_CHECKS(i).value);
            
            write(report_line, string'("Cycle "));
            write(report_line, cycle_counter);
            write(report_line, string'(": "));
            
            if check_passed then
                write(report_line, string'("PASS - "));
                num_tests_passed <= num_tests_passed + 1;
            else
                write(report_line, string'("FAIL - "));
                num_tests_failed <= num_tests_failed + 1;
            end if;
            
            write(report_line, string'("Expected: 0x"));
            hwrite(report_line, OUTPUT_CHECKS(i).value);
            write(report_line, string'(", Got: 0x"));
            hwrite(report_line, output_data);
            writeline(output, report_line);
        end loop;
        
        -- Final Status Register Check
        wait until cycle_counter = END_EXECUTION;
        wait for CLK_PERIOD; 
        
        if ENABLE_FINAL_SR_CHECK then
            write(report_line, string'("=== FINAL STATUS REGISTER CHECK ==="));
            writeline(output, report_line);
            
            if output_data = EXPECTED_SR_FINAL then
                write(report_line, string'("PASS - "));
                num_tests_passed <= num_tests_passed + 1;
            else
                write(report_line, string'("FAIL - "));
                num_tests_failed <= num_tests_failed + 1;
                assert false report "Final Status Register Mismatch" severity error;
            end if;

            write(report_line, string'("Expected: 0x"));
            hwrite(report_line, EXPECTED_SR_FINAL);
            write(report_line, string'(", Got: 0x"));
            hwrite(report_line, output_data);
            writeline(output, report_line);
        end if;
        
        wait for CLK_PERIOD;
        
        -- Final summary
        write(report_line, string'(""));
        writeline(output, report_line);
        write(report_line, string'("=== TEST SUMMARY ==="));
        writeline(output, report_line);
        write(report_line, string'("Total checks: "));
        write(report_line, num_tests_passed + num_tests_failed);
        writeline(output, report_line);
        write(report_line, string'("Passed: "));
        write(report_line, num_tests_passed);
        writeline(output, report_line);
        write(report_line, string'("Failed: "));
        write(report_line, num_tests_failed);
        writeline(output, report_line);
        
        if num_tests_failed = 0 then
            write(report_line, string'(""));
            writeline(output, report_line);
            write(report_line, string'("*** ALL TESTS PASSED ***"));
            writeline(output, report_line);
        else
            write(report_line, string'(""));
            writeline(output, report_line);
            write(report_line, string'("*** SOME TESTS FAILED ***"));
            writeline(output, report_line);
            assert false report "Test failed" severity failure;
        end if;
        
        -- Ending the test
        test_completed <= true;
        wait;
    end process;
    
end Behavioral;