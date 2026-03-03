library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: DataFlow_Test
    -- Description: Test MOV/RCSR/IN/OUT.
    
    constant END_EXECUTION : natural := 20;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 2;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"AA"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 13, value => x"55") -- IN at Instruction 11 (Cycle 13)
    );

    constant NUM_OUTPUT_CHECKS : natural := 7;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 5, value => x"AA"), -- OUT at Instr 2 (Cycle 5)
        1 => (cycle => 7, value => x"AA"), -- OUT at Instr 4 (Cycle 7)
        2 => (cycle => 9, value => x"AA"), -- OUT at Instr 6 (Cycle 9)
        3 => (cycle => 11, value => x"01"), -- OUT at Instr 8 (Cycle 11)
        4 => (cycle => 13, value => x"01"), -- OUT at Instr 10 (Cycle 13)
        5 => (cycle => 17, value => x"01"), -- OUT at Instr 14 (Cycle 17)
        6 => (cycle => 18, value => x"55") -- OUT at Instr 15 (Cycle 18)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"00";

end package TB_EXPECTED;
