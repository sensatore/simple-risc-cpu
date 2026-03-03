library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: Full_ALU_Test
    -- Description: Test flag persistence across ALU operations.
    
    constant END_EXECUTION : natural := 25;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 4;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"FF"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"01"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 10, value => x"10"), -- IN at Instruction 8 (Cycle 10)
        3 => (cycle => 11, value => x"10") -- IN at Instruction 9 (Cycle 11)
    );

    constant NUM_OUTPUT_CHECKS : natural := 4;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 7, value => x"0D"), -- OUT at Instr 4 (Cycle 7)
        1 => (cycle => 10, value => x"0D"), -- OUT at Instr 7 (Cycle 10)
        2 => (cycle => 20, value => x"0D"), -- OUT at Instr 12 (Cycle 20)
        3 => (cycle => 23, value => x"0D") -- OUT at Instr 15 (Cycle 23)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"0C";

end package TB_EXPECTED;
