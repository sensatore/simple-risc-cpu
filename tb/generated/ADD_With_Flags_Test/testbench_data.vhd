library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: ADD_With_Flags_Test
    -- Description: Test ADD flags.
    
    constant END_EXECUTION : natural := 20;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 5;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"FF"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"01"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 8, value => x"FF"), -- IN at Instruction 6 (Cycle 8)
        3 => (cycle => 9, value => x"02"), -- IN at Instruction 7 (Cycle 9)
        4 => (cycle => 14, value => x"00") -- IN at Instruction 12 (Cycle 14)
    );

    constant NUM_OUTPUT_CHECKS : natural := 5;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 6, value => x"00"), -- OUT at Instr 3 (Cycle 6)
        1 => (cycle => 8, value => x"0D"), -- OUT at Instr 5 (Cycle 8)
        2 => (cycle => 13, value => x"01"), -- OUT at Instr 10 (Cycle 13)
        3 => (cycle => 14, value => x"05"), -- OUT at Instr 11 (Cycle 14)
        4 => (cycle => 18, value => x"09") -- OUT at Instr 15 (Cycle 18)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"08";

end package TB_EXPECTED;
