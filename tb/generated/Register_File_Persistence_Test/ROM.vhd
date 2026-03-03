library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity ROM is
    Port (
        address : in  std_logic_vector(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);
        data    : out std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0)
    );
end ROM;

architecture Behavioral of ROM is
    type rom_type is array (0 to NUM_INSTRUCTIONS_ROM - 1) 
        of std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);

    constant MEMORY : rom_type := (
         0 => x"A0",  -- Address 0
         1 => x"00",  -- Address 1
         2 => x"C0",  -- Address 2
         3 => x"A8",  -- Address 3
         4 => x"2A",  -- Address 4
         5 => x"C8",  -- Address 5
         6 => x"B0",  -- Address 6
         7 => x"D0",  -- Address 7
         8 => x"04",  -- Address 8
         9 => x"2C",  -- Address 9
        10 => x"70",  -- Address 10
        11 => x"B8",  -- Address 11
        12 => x"5C",  -- Address 12
        13 => x"1E",  -- Address 13
        14 => x"E0",  -- Address 14
        15 => x"C0"  -- Address 15
    );

begin
    data <= MEMORY(to_integer(unsigned(address)));
end Behavioral;
