library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: ADD_No_Flags_Test
    -- Description: Test ADD without flags.
    
    constant END_EXECUTION : natural := 20;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 4;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"05"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"03"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 6, value => x"02"), -- IN at Instruction 4 (Cycle 6)
        3 => (cycle => 9, value => x"04") -- IN at Instruction 7 (Cycle 9)
    );

    constant NUM_OUTPUT_CHECKS : natural := 6;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 6, value => x"08"), -- OUT at Instr 3 (Cycle 6)
        1 => (cycle => 9, value => x"0A"), -- OUT at Instr 6 (Cycle 9)
        2 => (cycle => 12, value => x"0E"), -- OUT at Instr 9 (Cycle 12)
        3 => (cycle => 14, value => x"13"), -- OUT at Instr 11 (Cycle 14)
        4 => (cycle => 16, value => x"1B"), -- OUT at Instr 13 (Cycle 16)
        5 => (cycle => 18, value => x"25") -- OUT at Instr 15 (Cycle 18)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"00";

end package TB_EXPECTED;
