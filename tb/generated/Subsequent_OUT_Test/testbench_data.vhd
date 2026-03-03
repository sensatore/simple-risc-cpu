library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: Subsequent_OUT_Test
    -- Description: Verifies that the delay introduced by the OUT register is respected with subsequent OUT
    
    constant END_EXECUTION : natural := 25;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 4;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"03"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"02"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 5, value => x"0A"), -- IN at Instruction 3 (Cycle 5)
        3 => (cycle => 15, value => x"01") -- IN at Instruction 8 (Cycle 15)
    );

    constant NUM_OUTPUT_CHECKS : natural := 4;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 20, value => x"28"), -- OUT at Instr 12 (Cycle 20)
        1 => (cycle => 21, value => x"42"), -- OUT at Instr 13 (Cycle 21)
        2 => (cycle => 22, value => x"29"), -- OUT at Instr 14 (Cycle 22)
        3 => (cycle => 23, value => x"19") -- OUT at Instr 15 (Cycle 23)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"00";

end package TB_EXPECTED;
