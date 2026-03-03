library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity PipelinedMultiplier is
    Port (
        clk            : in  std_logic;
        rst            : in  std_logic;

        -- Input from DataPath to start multiplication of operands
        start_mul      : in  std_logic;
        
        -- Operands from DataPath
        operand_a      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        operand_b      : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        
        -- Outputs to DataPath: result, flags and notification of MUL finished
        result         : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        overflow_flag  : out std_logic;
        zero_flag      : out std_logic;
        mul_done       : out std_logic
    );
end PipelinedMultiplier;

architecture Behavioral of PipelinedMultiplier is
    
    -- STAGE 1: Input Registers
    signal stage1_a_reg     : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal stage1_b_reg     : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal stage1_valid_reg : std_logic;
    
    -- STAGE 2: Multiplication into internal register (MREG)
    signal stage2_mult_reg          : std_logic_vector(NUM_BITS_REGISTERS*2 - 1 downto 0);
    signal stage2_valid_reg         : std_logic;
    
    -- STAGE 3: Output register (PREG) 
    signal stage3_product_reg       : std_logic_vector(NUM_BITS_REGISTERS*2 - 1 downto 0);
    signal stage3_valid_reg         : std_logic;

    -- DSP attributes - force full pipeline
    attribute use_dsp : string;
    attribute use_dsp of stage2_mult_reg : signal is "yes";

begin

    -- STAGE 1: Input registers
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                stage1_a_reg     <= (others => '0');
                stage1_b_reg     <= (others => '0');
                stage1_valid_reg <= '0';
            elsif start_mul = '1' then
                stage1_a_reg     <= operand_a;
                stage1_b_reg     <= operand_b;
                stage1_valid_reg <= '1';
            else
                stage1_valid_reg <= '0';
            end if;
        end if;
    end process;

    -- STAGE 2: Multiply and register (MREG)
    process(clk)
    begin
        if rising_edge(clk) then
            -- Outside of reset block because otherwise DRC about not inferred pipeline
            stage2_mult_reg  <= std_logic_vector(unsigned(stage1_a_reg) * unsigned(stage1_b_reg));

            if rst = '1' then
                stage2_valid_reg <= '0';
            else
                stage2_valid_reg <= stage1_valid_reg;
            end if;
        end if;
    end process;

    -- STAGE 3: Output register (PREG)
    process(clk)
    begin
        if rising_edge(clk) then
            -- Outside of reset block because otherwise DRC about not inferred pipeline
            stage3_product_reg <= stage2_mult_reg;
            
            if rst = '1' then
                stage3_valid_reg <= '0';
            else
                stage3_valid_reg <= stage2_valid_reg;
            end if;
        end if;
    end process;
    
    -- Outputs
    result        <= stage3_product_reg(NUM_BITS_REGISTERS - 1 downto 0);
    overflow_flag <= '1' when unsigned(stage3_product_reg(NUM_BITS_REGISTERS*2 - 1 downto NUM_BITS_REGISTERS)) /= 0 
                 else '0';
    zero_flag     <= '1' when unsigned(stage3_product_reg(NUM_BITS_REGISTERS - 1 downto 0)) = 0 
                 else '0';

    mul_done      <= stage3_valid_reg;
    
end Behavioral;