library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: Register_File_Persistence_Test
    -- Description: Tests operations on all registers and OP Rx, Rx to ensure correctness of dual read port.
    
    constant END_EXECUTION : natural := 30;

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
    constant NUM_INPUTS : natural := 4;
    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (
        0 => (cycle => 2, value => x"05"), -- IN at Instruction 0 (Cycle 2)
        1 => (cycle => 5, value => x"10"), -- IN at Instruction 3 (Cycle 5)
        2 => (cycle => 13, value => x"AA"), -- IN at Instruction 6 (Cycle 13)
        3 => (cycle => 23, value => x"00") -- IN at Instruction 11 (Cycle 23)
    );

    constant NUM_OUTPUT_CHECKS : natural := 4;
    type output_check_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    end record;
    type output_check_array_t is array (natural range <>) of output_check_t;
    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (
        0 => (cycle => 5, value => x"0A"), -- OUT at Instr 2 (Cycle 5)
        1 => (cycle => 13, value => x"00"), -- OUT at Instr 5 (Cycle 13)
        2 => (cycle => 15, value => x"AA"), -- OUT at Instr 7 (Cycle 15)
        3 => (cycle => 28, value => x"09") -- OUT at Instr 15 (Cycle 28)
    );
    constant ENABLE_FINAL_SR_CHECK : boolean := true;
    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"08";

end package TB_EXPECTED;
