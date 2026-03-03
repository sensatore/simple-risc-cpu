library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity RegisterFile is
    Port (
        clk       : in  std_logic;
        rst       : in  std_logic;

        -- Read ports
        read_addr_a : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        read_data_a : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);

        read_addr_b : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        read_data_b : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);

        -- Write port
        write_enable : in  std_logic;
        write_addr   : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        write_data   : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0)
    );
end RegisterFile;

architecture Behavioral of RegisterFile is
    -- Register file type: it is an array of equally sized registers
    type reg_array_type is array (0 to NUM_REGISTERS - 1) of
        std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);

    signal registers : reg_array_type;
begin
    
    -- Synchronous write implementation
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                registers <= (others => (others => '0')); 
            elsif write_enable = '1' then 
                registers(to_integer(unsigned(write_addr))) <= write_data;
            end if;
        end if;
    end process;
    
    -- Asynchronous read implementation
    read_data_a <= registers(to_integer(unsigned(read_addr_a)));
    read_data_b <= registers(to_integer(unsigned(read_addr_b)));
    
end Behavioral;