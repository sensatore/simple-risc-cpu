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
         1 => x"A8",  -- Address 1
         2 => x"02",  -- Address 2
         3 => x"B0",  -- Address 3
         4 => x"28",  -- Address 4
         5 => x"46",  -- Address 5
         6 => x"16",  -- Address 6
         7 => x"18",  -- Address 7
         8 => x"B0",  -- Address 8
         9 => x"04",  -- Address 9
        10 => x"52",  -- Address 10
        11 => x"1A",  -- Address 11
        12 => x"C0",  -- Address 12
        13 => x"C8",  -- Address 13
        14 => x"D0",  -- Address 14
        15 => x"D8"  -- Address 15
    );

begin
    data <= MEMORY(to_integer(unsigned(address)));
end Behavioral;
