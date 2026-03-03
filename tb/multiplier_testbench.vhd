library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;

use work.CPU_CONSTANTS.all;

entity multiplier_testbench is
end multiplier_testbench;

architecture Behavioral of multiplier_testbench is
    
    component PipelinedMultiplier
        Port (
            clk            : in  std_logic;
            rst            : in  std_logic;
            start_mul      : in  std_logic;
            operand_a      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            operand_b      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            result         : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            overflow_flag  : out std_logic;
            zero_flag      : out std_logic;
            mul_done       : out std_logic
        );
    end component;
    
    -- Test signals
    signal clk_tb       : std_logic := '0';
    signal rst_tb       : std_logic := '0';
    signal start_mul_tb : std_logic := '0';
    signal operand_a_tb : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => '0');
    signal operand_b_tb : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => '0');
    signal result_tb    : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => '0');
    signal overflow_tb  : std_logic := '0';
    signal zero_tb      : std_logic := '0';
    signal mul_done_tb  : std_logic := '0';
    
    constant T_clk : time := 10 ns;
    signal test_running : boolean := true;

begin
    
    multiplier_inst: PipelinedMultiplier
        port map (
            clk           => clk_tb,
            rst           => rst_tb,
            start_mul     => start_mul_tb,
            operand_a     => operand_a_tb,
            operand_b     => operand_b_tb,
            result        => result_tb,
            overflow_flag => overflow_tb,
            zero_flag     => zero_tb,
            mul_done      => mul_done_tb
        );
    
    -- Clock generation
    clk_process: process
    begin
        while test_running loop
            clk_tb <= '0';
            wait for T_clk/2;
            clk_tb <= '1';
            wait for T_clk/2;
        end loop;
        wait;
    end process;
    
    stim_proc: process
        variable l : line;
        
        -- Statistics counters
        variable tests_passed : integer := 0;
        variable tests_failed : integer := 0;
        
        -- Results variables
        variable full_product        : unsigned(NUM_BITS_REGISTERS*2 - 1 downto 0);
        variable expected_result_uns : unsigned(NUM_BITS_REGISTERS - 1 downto 0);
        variable expected_overflow   : std_logic;
        variable expected_zero       : std_logic;
        
    begin
        
        write(l, string'("========================================"));
        writeline(output, l);
        write(l, string'("PIPELINED MULTIPLIER TESTBENCH"));
        writeline(output, l);
        write(l, string'("========================================"));
        writeline(output, l);
        
        -- Reset
        rst_tb <= '1';
        wait for T_clk * 2;
        rst_tb <= '0';
        wait for T_clk;
        
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("Testing all MUL products"));
        writeline(output, l);
        write(l, string'("----------------------------------------"));
        writeline(output, l);

        for i in 0 to (2**NUM_BITS_REGISTERS - 1) loop
            for j in 0 to (2**NUM_BITS_REGISTERS - 1) loop
                
                operand_a_tb <= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS));
                operand_b_tb <= std_logic_vector(to_unsigned(j, NUM_BITS_REGISTERS));
                
                -- Starting the multiplication
                wait until rising_edge(clk_tb);
                start_mul_tb <= '1';
                wait until rising_edge(clk_tb);
                start_mul_tb <= '0';
                
                -- Waiting for multiplication to finish
                -- Check for 10 cycle not ending loop -> bugs
                loop_wait: for k in 0 to 10 loop 
                    wait until rising_edge(clk_tb);
                    if mul_done_tb = '1' then
                        exit loop_wait;
                    end if;
                    
                    if k = 10 then
                        assert false report "Timeout waiting for mul_done" severity failure;
                    end if;
                end loop;
                
                wait until rising_edge(clk_tb);
                
                -- Product on 2N bits
                full_product := to_unsigned(i, NUM_BITS_REGISTERS) * to_unsigned(j, NUM_BITS_REGISTERS);
                
                -- Expected Result on N bits
                expected_result_uns := resize(full_product, NUM_BITS_REGISTERS);
                
                -- Expected Overflow
                if full_product(NUM_BITS_REGISTERS*2 - 1 downto NUM_BITS_REGISTERS) /= 0 then
                    expected_overflow := '1';
                else
                    expected_overflow := '0';
                end if;

                -- Expected Zero
                if expected_result_uns = 0 then
                    expected_zero := '1';
                else
                    expected_zero := '0';
                end if;
                
                -- Comparing results
                if result_tb    /= std_logic_vector(expected_result_uns) or 
                   overflow_tb  /= expected_overflow or 
                   zero_tb      /= expected_zero then
                   
                    write(l, string'("  [FAIL] Mul Error at "));
                    write(l, i); write(l, string'(" x ")); write(l, j);
                    
                    write(l, string'(" | Exp: 0x")); hwrite(l, std_logic_vector(expected_result_uns));
                    write(l, string'(" OVF=")); write(l, expected_overflow);
                    write(l, string'(" Z=")); write(l, expected_zero);
                    
                    write(l, string'(" | Got: 0x")); hwrite(l, result_tb);
                    write(l, string'(" OVF=")); write(l, overflow_tb);
                    write(l, string'(" Z=")); write(l, zero_tb);
                    
                    writeline(output, l);
                    tests_failed := tests_failed + 1;
                else
                    tests_passed := tests_passed + 1;
                end if;
                
            end loop;
        end loop;
        
        write(l, string'("  [DONE] Completed MUL Test"));
        writeline(output, l);

        -- Final Summary
        wait for T_clk * 2;
        
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("========================================"));
        writeline(output, l);
        write(l, string'("MULTIPLIER TEST SUMMARY"));
        writeline(output, l);
        write(l, string'("========================================"));
        writeline(output, l);
        write(l, string'("Total Tests: "));
        write(l, tests_passed + tests_failed);
        writeline(output, l);
        write(l, string'("Passed:      "));
        write(l, tests_passed);
        writeline(output, l);
        write(l, string'("Failed:      "));
        write(l, tests_failed);
        writeline(output, l);
        
        if tests_failed = 0 then
            write(l, string'("STATUS: ALL TESTS PASSED"));
        else
            write(l, string'("STATUS: FAILURES DETECTED"));
        end if;
        writeline(output, l);
        
        test_running <= false;
        wait;
        
    end process;

end Behavioral;