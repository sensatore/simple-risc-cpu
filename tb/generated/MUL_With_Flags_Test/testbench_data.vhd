library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: MUL_With_Flags_Test
    -- Description: Test MUL flags
    
    constant END_EXECUTION : natural := 35;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 6;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"00"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 3, value => x"05"), -- IN at Instruction 1 (Cycle 3)
        2 => (cycle => 13, value => x"10"), -- IN at Instruction 6 (Cycle 13)
        3 => (cycle => 14, value => x"10"), -- IN at Instruction 7 (Cycle 14)
        4 => (cycle => 24, value => x"10"), -- IN at Instruction 12 (Cycle 24)
        5 => (cycle => 25, value => x"11") -- IN at Instruction 13 (Cycle 25)
    );

    constant NUM_OUTPUT_CHECKS : natural := 5;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 11, value => x"00"), -- OUT at Instr 3 (Cycle 11)
        1 => (cycle => 13, value => x"09"), -- OUT at Instr 5 (Cycle 13)
        2 => (cycle => 22, value => x"00"), -- OUT at Instr 9 (Cycle 22)
        3 => (cycle => 24, value => x"0D"), -- OUT at Instr 11 (Cycle 24)
        4 => (cycle => 33, value => x"10") -- OUT at Instr 15 (Cycle 33)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"04";

end package TB_EXPECTED;
