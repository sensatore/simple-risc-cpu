library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: Illegal Instruction Test
    -- Description: Tests Halting of the CPU after an illegal instruction.
    
    constant END_EXECUTION : natural := 25;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 2;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"FF"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"01") -- IN at Instruction 1 (Cycle 3)
    );

    constant NUM_OUTPUT_CHECKS : natural := 0;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to -1) := (others => (cycle => 0, value => x"00"));
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"0C";

end package TB_EXPECTED;
