library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: Full_Integration_Test
    -- Description: Complete test using all instruction types
    
    constant END_EXECUTION : natural := 25;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 3;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"04"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"03"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 17, value => x"80") -- IN at Instruction 10 (Cycle 17)
    );

    constant NUM_OUTPUT_CHECKS : natural := 6;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 6, value => x"07"), -- OUT at Instr 3 (Cycle 6)
        1 => (cycle => 13, value => x"1C"), -- OUT at Instr 5 (Cycle 13)
        2 => (cycle => 15, value => x"38"), -- OUT at Instr 7 (Cycle 15)
        3 => (cycle => 17, value => x"01"), -- OUT at Instr 9 (Cycle 17)
        4 => (cycle => 20, value => x"40"), -- OUT at Instr 12 (Cycle 20)
        5 => (cycle => 22, value => x"80") -- OUT at Instr 14 (Cycle 22)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"00";

end package TB_EXPECTED;
