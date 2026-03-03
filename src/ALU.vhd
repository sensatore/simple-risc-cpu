library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity ALU is
    Port (
        -- Instruction to execute
        opcode         : in std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
        fn_bit         : in std_logic;

        -- Operands from Register File
        operand_a      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        operand_b      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        -- Result to be written in a register
        result         : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
       
        -- Flags (bits of the Status Register to update)
        zero_flag      : out std_logic;
        overflow_flag  : out std_logic;
        shift_bit      : out std_logic
    );
end ALU;

architecture Behavioral of ALU is
    -- Includes the overflow bit
    signal adder_output : std_logic_vector(NUM_BITS_REGISTERS downto 0);

    -- Shift results
    signal shift_right : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal shift_left  : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
begin

    adder_output <= std_logic_vector(unsigned('0' & operand_a) + unsigned('0' & operand_b));
    
    -- Shift operations
    shift_right  <= '0' & operand_a(NUM_BITS_REGISTERS - 1 downto 1);
    shift_left   <= operand_a(NUM_BITS_REGISTERS - 2 downto 0) & '0';
    
    -- Process for assigning final result based on the instruction to execute
    result_mux: process(opcode, fn_bit, operand_a, adder_output, shift_left, shift_right)
    begin
        case opcode is
            when OPCODE_ADD =>
                -- Taking only the last NUM_BITS_REGISTERS, neglecting the overflow bit
                result <= adder_output(NUM_BITS_REGISTERS - 1 downto 0);
            when OPCODE_MOV =>
                result <= operand_a;
            when OPCODE_SHIFT =>
                if fn_bit = FN_LSL then -- Left  shift
                    result <= shift_left;
                else                    -- Right shift
                    result <= shift_right;
                end if;
            when others =>
                -- Default case
                result <= operand_a;
        end case;
    end process;
    
    -- Process for generation of zero flag
    zero_flag_gen: process(opcode, adder_output)
    begin
        if opcode = OPCODE_ADD and unsigned(adder_output(NUM_BITS_REGISTERS - 1 downto 0)) = 0 then
            zero_flag <= '1';
        else 
            zero_flag <= '0';
        end if; 
    end process; 

    -- Process for generation of overflow flag
    overflow_flag_gen: process(opcode, adder_output)
    begin
        if opcode = OPCODE_ADD then
            overflow_flag <= adder_output(NUM_BITS_REGISTERS);
        else
            overflow_flag <= '0';
        end if;
    end process;

    -- Process for generation of shift flag
    shift_bit_gen: process(opcode, fn_bit, operand_a)
    begin
        if opcode = OPCODE_SHIFT and fn_bit = FN_LSL then    -- Left shift
            shift_bit <= operand_a(NUM_BITS_REGISTERS - 1); 
        elsif opcode = OPCODE_SHIFT and fn_bit = FN_LSR then -- Right shift
            shift_bit <= operand_a(0);
        else
            shift_bit <= '0';
        end if;
    end process;

end Behavioral;