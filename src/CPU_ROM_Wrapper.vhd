library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

entity CPU_ROM_Wrapper is
    Port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        input_data  : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
        output_data : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
    );
end CPU_ROM_Wrapper;

architecture Behavioral of CPU_ROM_Wrapper is
    
    -- Signals to connect CPU <-> ROM
    signal instruction : std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
    signal pc          : std_logic_vector(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);

    component RISC_CPU is
        Port (
            clk    : in  std_logic;
            rst    : in  std_logic;
            
            -- ROM communication
            instr  : in  std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
            pc     : out std_logic_vector(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);
            
            -- CPU I/O
            input  : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
            output : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
        );
    end component;

    component ROM is 
        Port (
            address : in  std_logic_vector(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);
            data    : out std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0)
        );
    end component;

begin

    -- Instantiation of the CPU
    risc_cpu_inst: RISC_CPU
        port map (
            clk    => clk,
            rst    => rst,
            instr  => instruction,
            pc     => pc,
            input  => input_data,
            output => output_data
        );

    -- Instantiation of the ROM, commanded by the Program Counter
    ROM_inst: ROM 
        port map (
            address  => pc,
            data     => instruction
        );

end Behavioral;