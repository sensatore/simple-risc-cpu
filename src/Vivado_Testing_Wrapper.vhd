library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

entity Vivado_Testing_Wrapper is
    Port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        input  : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
        output : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
    );
end Vivado_Testing_Wrapper;

architecture Behavioral of Vivado_Testing_Wrapper is
    -- Barrier Register for input
    signal input_barrier_reg : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    
    -- Signal from CPU output
    signal cpu_output : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
    
    component CPU_ROM_Wrapper is
        Port (
            clk         : in  std_logic;
            rst         : in  std_logic;
            input_data  : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
            output_data : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
        );
    end component;
    
begin
    -- Instantiation of the CPU ROM Wrapper 
    CPU_ROM_Wrapper_inst: CPU_ROM_Wrapper
        port map (
            clk         => clk,
            rst         => rst,
            input_data  => input_barrier_reg,
            output_data => cpu_output
        );
    
    -- Input barrier register process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                input_barrier_reg <= (others => '0');
            else
                input_barrier_reg <= input;
            end if;
        end if;
    end process;
    
    -- Direct output connection (CPU already has registered output)
    -- hence no output register barrier is needed
    output <= cpu_output;
    
end Behavioral;