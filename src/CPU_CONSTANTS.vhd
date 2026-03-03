library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.MATH_REAL.ALL;

package CPU_CONSTANTS is
    -- NOTE: log2 returns 1 if argument is 0: therefore, it won't be correct because 
    -- for example NUM_BITS_REGISTER_ADDR will be 0, so the signal will be declared like 
    -- std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0), so the signal will appear in 
    -- ModelSim like "NULL vector", which is a logical bug. For that case, a manual implementation
    -- would be needed, to ensure that the addr. size is 1.
    -- Assumption: number of registers and instructions >= 2 (the requirements satisfy that)

    -- REGISTER INFO
    constant NUM_REGISTERS          : natural := 4; -- R0 to R3
    constant NUM_BITS_REGISTERS     : natural := 8;
    constant NUM_BITS_REGISTER_ADDR : natural := integer(ceil(log2(real(NUM_REGISTERS)))); -- 2

    -- ROM INFO
    constant NUM_INSTRUCTIONS_ROM : natural := 16;
    constant NUM_BITS_INSTRUCTION : natural := 8;
    constant NUM_BITS_INSTRUCTION_ADDRESS : natural := integer(ceil(log2(real(NUM_INSTRUCTIONS_ROM)))); -- 4  
    -- I/O INFO
    -- Current implementation assumes that NUM_BITS_INPUT = NUM_BITS_OUTPUT = NUM_BITS_REGISTERS
    constant NUM_BITS_INPUT  : natural := 8; 
    constant NUM_BITS_OUTPUT : natural := 8;

    -- STATUS REGISTER (SR) BITS INDEXES
    constant SR_BIT_Z  : natural := 3;
    constant SR_BIT_OF : natural := 2;
    constant SR_BIT_SH : natural := 1;
    constant SR_BIT_OP : natural := 0;

    -- INSTRUCTION OPCODES
    constant NUM_BITS_OPCODE : natural := 3;
    constant OPCODE_ADD      : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "000"; 
    constant OPCODE_MUL      : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "001";
    constant OPCODE_MOV      : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "010";
    constant OPCODE_SHIFT    : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "011";
    constant OPCODE_IN       : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "101";
    constant OPCODE_OUT      : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "110";
    constant OPCODE_RCSR     : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) := "111";

    -- INSTRUCTION FUNCTION BITS
    constant FN_LSL : std_logic := '0';
    constant FN_LSR : std_logic := '1';

    -- DECODING HELPER CONSTANTS
    -- Structure of instruction is:
    -- OPCODE (3 bits) Rx(2 bits) Ry(2 bits) Fn(1 bits)
    -- Opcode delimiters
    constant OPCODE_MSB : natural := NUM_BITS_INSTRUCTION - 1;
    constant OPCODE_LSB : natural := OPCODE_MSB - (NUM_BITS_OPCODE - 1);

    -- Rx delimiters
    constant RX_MSB     : natural := OPCODE_LSB - 1;
    constant RX_LSB     : natural := RX_MSB - (NUM_BITS_REGISTER_ADDR - 1);

    -- Ry delimiters
    constant RY_MSB     : natural := RX_LSB - 1;
    constant RY_LSB     : natural := RY_MSB - (NUM_BITS_REGISTER_ADDR - 1);

    -- Fn index
    constant FN_INDEX   : natural := RY_LSB - 1;
       
end package CPU_CONSTANTS;
