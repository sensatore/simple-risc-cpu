library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: MUL_No_Flags_Test
    -- Description: Test MUL without flags.
    
    constant END_EXECUTION : natural := 45;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 5;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"02"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"03"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 11, value => x"02"), -- IN at Instruction 4 (Cycle 11)
        3 => (cycle => 19, value => x"02"), -- IN at Instruction 7 (Cycle 19)
        4 => (cycle => 34, value => x"03") -- IN at Instruction 12 (Cycle 34)
    );

    constant NUM_OUTPUT_CHECKS : natural := 5;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 11, value => x"06"), -- OUT at Instr 3 (Cycle 11)
        1 => (cycle => 19, value => x"0C"), -- OUT at Instr 6 (Cycle 19)
        2 => (cycle => 27, value => x"18"), -- OUT at Instr 9 (Cycle 27)
        3 => (cycle => 34, value => x"30"), -- OUT at Instr 11 (Cycle 34)
        4 => (cycle => 42, value => x"90") -- OUT at Instr 14 (Cycle 42)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"00";

end package TB_EXPECTED;
