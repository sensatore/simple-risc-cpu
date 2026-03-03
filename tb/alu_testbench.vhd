library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use IEEE.STD_LOGIC_TEXTIO.ALL;
use work.CPU_CONSTANTS.all;

entity alu_testbench is
end alu_testbench;

architecture Behavioral of alu_testbench is

    component ALU
        Port (
            opcode        : in std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
            fn_bit        : in std_logic;
            operand_a     : in std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            operand_b     : in std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            result        : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            zero_flag     : out std_logic;
            overflow_flag : out std_logic;
            shift_bit     : out std_logic
        );
    end component;

    -- Inputs
    signal opcode_tb     : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := (others => '0');
    signal fn_bit_tb     : std_logic := '0';
    signal operand_a_tb  : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => '0');
    signal operand_b_tb  : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => '0');
    
    -- Outputs
    signal result_tb     : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal zero_tb       : std_logic := '0';
    signal overflow_tb   : std_logic := '0';
    signal shift_bit_tb  : std_logic := '0';

    constant T_step : time := 10 ns;
    
begin

    alu_inst: ALU 
    Port Map (
        opcode        => opcode_tb,
        fn_bit        => fn_bit_tb,
        operand_a     => operand_a_tb,
        operand_b     => operand_b_tb,
        result        => result_tb,
        zero_flag     => zero_tb,
        overflow_flag => overflow_tb,
        shift_bit     => shift_bit_tb
    );

    -- Stimulus Process
    stim_proc: process
        variable l : line;
        
        -- Statistics counters
        variable tests_passed : integer := 0;
        variable tests_failed : integer := 0;
        
        -- Sum computed result 
        variable temp_sum            : unsigned(NUM_BITS_REGISTERS downto 0);
        -- Sum expected result
        variable expected_sum_unsigned : unsigned(NUM_BITS_REGISTERS - 1 downto 0);
        
        -- Flags
        variable expected_overflow  : std_logic;
        variable expected_zero      : std_logic;
        variable expected_shift_bit : std_logic;
        
        -- Shift results
        variable expected_lsl_result : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        variable expected_lsr_result : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    begin
        wait for 50 ns;
        report "Starting ALU Testbench..." severity note;

        -- TEST 1: MOV
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("TEST 1: MOV Instruction"));
        writeline(output, l);
        write(l, string'("----------------------------------------"));
        writeline(output, l);
        
        opcode_tb <= OPCODE_MOV;
        
        for i in 0 to (2**NUM_BITS_REGISTERS - 1) loop
            for j in 0 to (2**NUM_BITS_REGISTERS - 1) loop
                operand_a_tb <= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS));
                operand_b_tb <= std_logic_vector(to_unsigned(j, NUM_BITS_REGISTERS));
                
                wait for T_step; 
                
                -- Result matches Operand A and all flags are zero
                if result_tb    /= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS)) or 
                   zero_tb      /= '0' or 
                   overflow_tb  /= '0' or 
                   shift_bit_tb /= '0' then
                   
                    write(l, string'("  [FAIL] MOV Error! A="));
                    write(l, i);
                    write(l, string'(" B="));
                    write(l, j);
                    
                    write(l, string'(" | Exp: 0x")); 
                    hwrite(l, std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS)));
                    
                    write(l, string'(" | Got: 0x")); 
                    hwrite(l, result_tb);
                    
                    write(l, string'(" Z=")); write(l, zero_tb);
                    write(l, string'(" OVF=")); write(l, overflow_tb);
                    write(l, string'(" SB=")); write(l, shift_bit_tb);
                    
                    writeline(output, l);
                    tests_failed := tests_failed + 1;
                else
                    tests_passed := tests_passed + 1;
                end if;
            end loop;
        end loop;

        write(l, string'("  [INFO] Completed MOV test."));
        writeline(output, l);

        -- TEST 2: ADD Instruction
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("TEST 2: ADD Instruction"));
        writeline(output, l);
        write(l, string'("----------------------------------------"));
        writeline(output, l);
        
        opcode_tb <= OPCODE_ADD;

        for i in 0 to (2**NUM_BITS_REGISTERS - 1) loop
            for j in 0 to (2**NUM_BITS_REGISTERS - 1) loop
                operand_a_tb <= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS));
                operand_b_tb <= std_logic_vector(to_unsigned(j, NUM_BITS_REGISTERS));

                wait for T_step;
                
                -- Sum on N+1 bits (e.g., 9 bits for 8-bit regs)
                temp_sum := resize(to_unsigned(i, NUM_BITS_REGISTERS), NUM_BITS_REGISTERS + 1) + 
                            resize(to_unsigned(j, NUM_BITS_REGISTERS), NUM_BITS_REGISTERS + 1);
                            
                -- Expected result truncated on N bits
                expected_sum_unsigned := resize(temp_sum, NUM_BITS_REGISTERS);
                expected_overflow := temp_sum(NUM_BITS_REGISTERS);

                -- Zero flag computation
                if expected_sum_unsigned = 0 then 
                    expected_zero := '1'; 
                else 
                    expected_zero := '0'; 
                end if;
                
                if result_tb    /= std_logic_vector(expected_sum_unsigned) or 
                   overflow_tb  /= expected_overflow or 
                   zero_tb      /= expected_zero or 
                   shift_bit_tb /= '0' then -- ADD does not use the shift bit
                   
                    write(l, string'("  [FAIL] Add Error found at "));
                    write(l, i); write(l, string'("+")); write(l, j);
                    
                    write(l, string'(" | Exp: 0x")); hwrite(l, std_logic_vector(expected_sum_unsigned));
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

        write(l, string'("  [DONE] Completed ADD tests"));
        writeline(output, l);
        
        -- Test 3: LSL
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("TEST 3: Left Shift (LSL) Instruction"));
        writeline(output, l);
        write(l, string'("----------------------------------------"));
        writeline(output, l);
        
        opcode_tb <= OPCODE_SHIFT;
        fn_bit_tb <= FN_LSL;
        
        for i in 0 to (2**NUM_BITS_REGISTERS - 1) loop
            for j in 0 to (2**NUM_BITS_REGISTERS - 1) loop
                operand_a_tb <= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS));
                operand_b_tb <= std_logic_vector(to_unsigned(j, NUM_BITS_REGISTERS)); 

                wait for T_step;

                -- Expected result
                expected_lsl_result := std_logic_vector(to_unsigned((i * 2) mod (2**NUM_BITS_REGISTERS), NUM_BITS_REGISTERS));
                -- Expected shift bit
                if operand_a_tb(NUM_BITS_REGISTERS - 1) = '1' then 
                    expected_shift_bit := '1'; 
                else 
                    expected_shift_bit := '0'; 
                end if;          

                -- Result and shift bit are the expected
                -- Zero and overflow flag always zero
                if result_tb    /= expected_lsl_result or 
                   shift_bit_tb /= expected_shift_bit or
                   overflow_tb  /= '0' or
                   zero_tb      /= '0' then
                   
                    write(l, string'("  [FAIL] LSL Error! A="));
                    write(l, i); write(l, string'(" B=")); write(l, j);
                    write(l, string'(" | Exp: 0x")); hwrite(l, expected_lsl_result);
                    write(l, string'(" SB=")); write(l, expected_shift_bit);
                    
                    write(l, string'(" | Got: 0x")); hwrite(l, result_tb);
                    write(l, string'(" SB=")); write(l, shift_bit_tb);
                    write(l, string'(" OVF=")); write(l, overflow_tb);
                    write(l, string'(" Z=")); write(l, zero_tb);
                    
                    writeline(output, l);
                    tests_failed := tests_failed + 1;
                else
                    tests_passed := tests_passed + 1;
                end if;
            end loop;
        end loop;

        write(l, string'("  [DONE] Completed LSL tests"));
        writeline(output, l);

        -- TEST 4: LSR
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("TEST 4: Right Shift (LSR) Instruction"));
        writeline(output, l);
        write(l, string'("----------------------------------------"));
        writeline(output, l);
        
        opcode_tb <= OPCODE_SHIFT;
        fn_bit_tb <= FN_LSR; 
        
        for i in 0 to (2**NUM_BITS_REGISTERS - 1) loop
            for j in 0 to (2**NUM_BITS_REGISTERS - 1) loop
                operand_a_tb <= std_logic_vector(to_unsigned(i, NUM_BITS_REGISTERS));
                operand_b_tb <= std_logic_vector(to_unsigned(j, NUM_BITS_REGISTERS));
                wait for T_step;
                
                -- Expected result
                expected_lsr_result := std_logic_vector(to_unsigned(i / 2, NUM_BITS_REGISTERS));
                -- Expected shift bit
                if (i mod 2) = 1 then expected_shift_bit := '1'; else expected_shift_bit := '0'; end if;
                
                -- Result and shift bit are the expected
                -- Zero and overflow flag always zero
                if result_tb    /= expected_lsr_result or 
                   shift_bit_tb /= expected_shift_bit or
                   overflow_tb  /= '0' or
                   zero_tb      /= '0' then
                   
                    write(l, string'("  [FAIL] LSR Error! A="));
                    write(l, i); write(l, string'(" B=")); write(l, j);
                    write(l, string'(" | Exp: 0x")); hwrite(l, expected_lsr_result);
                    write(l, string'(" SB=")); write(l, expected_shift_bit);
                    
                    write(l, string'(" | Got: 0x")); hwrite(l, result_tb);
                    write(l, string'(" SB=")); write(l, shift_bit_tb);
                    write(l, string'(" OVF=")); write(l, overflow_tb);
                    write(l, string'(" Z=")); write(l, zero_tb);
                    
                    writeline(output, l);
                    tests_failed := tests_failed + 1;
                else
                    tests_passed := tests_passed + 1;
                end if;
            end loop;
        end loop;

        write(l, string'("  [DONE] Completed LSR tests"));
        writeline(output, l);

        -- Final Summary
        write(l, string'(""));
        writeline(output, l);
        write(l, string'("========================================"));
        writeline(output, l);
        write(l, string'("ALU TEST SUMMARY"));
        writeline(output, l);
        write(l, string'("========================================"));
        writeline(output, l);
        write(l, string'("Total Checks: "));
        write(l, tests_passed + tests_failed);
        writeline(output, l);
        write(l, string'("Passed:       "));
        write(l, tests_passed);
        writeline(output, l);
        write(l, string'("Failed:       "));
        write(l, tests_failed);
        writeline(output, l);
        
        if tests_failed = 0 then
            write(l, string'("STATUS: ALL TESTS PASSED"));
        else
            write(l, string'("STATUS: FAILURES DETECTED"));
        end if;
        writeline(output, l);
        
        wait;
    end process;

end Behavioral;