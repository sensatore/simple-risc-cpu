library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity DataPath is
    Port (
        clk          : in std_logic;
        rst          : in std_logic;

        -- External I/O data for IN/OUT operations
        input_data   : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
        output_data  : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);

        -- Control signals from Control Unit for Register File
        reg_file_read_addr_a  : in std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        reg_file_read_addr_b  : in std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        reg_file_write_enable : in std_logic;
        reg_file_write_addr   : in std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        
        -- Control signals from Control Unit for ALU
        alu_opcode   : in std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
        fn_bit       : in std_logic;
        execute_alu  : in std_logic;

        -- Control signals for multiplication handling (from and to Control Unit)
        start_mul    : in  std_logic;
        mul_done     : out std_logic;
        
        -- Control signals from Control Unit for instruction execution
        execute_in   : in std_logic;
        execute_out  : in std_logic;
        execute_rcsr : in std_logic;
        write_mul_result : in std_logic;

        -- Control signal from Control Unit to notify when CPU is halted (to output SR)
        cpu_halted   : in std_logic;
        -- Control signal from Control Unit to notify when CPU is halting in the next
        -- cycle to clear OP bit from SR
        cpu_halting  : in std_logic;

        -- Control signal from Control Unit to enable increment of PC
        pc_increment_enable : in std_logic;
        
        -- Program Counter output
        pc_register_output : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0)
    );
end DataPath;

architecture Behavioral of DataPath is
    
    -- Register file output signals (for output data of read and write ports)
    signal reg_file_read_data_a : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal reg_file_read_data_b : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal reg_file_write_data  : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    
    -- ALU output signals
    signal alu_result        : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal alu_zero_flag     : std_logic;
    signal alu_overflow_flag : std_logic;
    signal alu_shift_bit     : std_logic;

    -- Multiplier output signals
    signal mul_result        : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal mul_overflow_flag : std_logic;
    signal mul_zero_flag     : std_logic;

    -- Internal helper signal, connecting mul_done from Multiplier to mul_done_reg
    signal mul_done_internal : std_logic;

    -- Pipelined registers for the output of the Multiplier
    signal mul_result_reg        : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    signal mul_overflow_flag_reg : std_logic;
    signal mul_zero_flag_reg     : std_logic;
    signal mul_done_reg          : std_logic;

    -- Status Register (SR) instantiation
    signal status_register : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);

    -- Program Counter Register (PC) instantiation
    signal program_counter_register : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);

    component RegisterFile
        Port (
            clk          : in  std_logic;
            rst          : in  std_logic;
            read_addr_a  : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            read_data_a  : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            read_addr_b  : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            read_data_b  : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            write_enable : in  std_logic;
            write_addr   : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            write_data   : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0)
        );
    end component;
    
    component ALU
        Port (
            opcode        : in  std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
            fn_bit        : in  std_logic;
            operand_a     : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            operand_b     : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            result        : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            zero_flag     : out std_logic;
            overflow_flag : out std_logic;
            shift_bit     : out std_logic
        );
    end component;
    
    component PipelinedMultiplier
        Port (
            clk           : in  std_logic;
            rst           : in  std_logic;
            start_mul     : in  std_logic;
            operand_a     : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            operand_b     : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            result        : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            overflow_flag : out std_logic;
            zero_flag     : out std_logic;
            mul_done      : out std_logic
        );
    end component;

begin
    
    -- Instantiation of the register file
    register_file_inst: RegisterFile
        port map (
            clk          => clk,
            rst          => rst,
            read_addr_a  => reg_file_read_addr_a,
            read_data_a  => reg_file_read_data_a,
            read_addr_b  => reg_file_read_addr_b,
            read_data_b  => reg_file_read_data_b,
            write_enable => reg_file_write_enable,
            write_addr   => reg_file_write_addr,
            write_data   => reg_file_write_data
        );
    
    -- Instantiation of ALU
    alu_inst: ALU
        port map (
            opcode        => alu_opcode,
            fn_bit        => fn_bit,
            operand_a     => reg_file_read_data_a,
            operand_b     => reg_file_read_data_b,
            result        => alu_result,
            zero_flag     => alu_zero_flag,
            overflow_flag => alu_overflow_flag,
            shift_bit     => alu_shift_bit
        );
    
    -- Instantiation of the pipelined multiplier
    multiplier_inst: PipelinedMultiplier
        port map (
            clk           => clk,
            rst           => rst,
            start_mul     => start_mul,
            operand_a     => reg_file_read_data_a,
            operand_b     => reg_file_read_data_b,
            result        => mul_result,
            overflow_flag => mul_overflow_flag,
            zero_flag     => mul_zero_flag,
            mul_done      => mul_done_internal
        );
    
    -- Wiring mul_done_reg to feedback signal to Control Unit
    mul_done <= mul_done_reg; 

    -- Register multiplier outputs
    mul_registers_proc: process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                mul_result_reg        <= (others => '0');
                mul_overflow_flag_reg <= '0';
                mul_zero_flag_reg     <= '0';
                mul_done_reg          <= '0';
            else
                mul_result_reg        <= mul_result;
                mul_overflow_flag_reg <= mul_overflow_flag;
                mul_zero_flag_reg     <= mul_zero_flag;
                mul_done_reg          <= mul_done_internal;
            end if;
        end if;
    end process;

    -- Write data for Register File: decides which data to write into register based on operation to execute
    reg_file_write_data <= alu_result      when execute_alu      = '1' else
                           mul_result_reg  when write_mul_result = '1' else
                           input_data      when execute_in       = '1' else
                           status_register when execute_rcsr     = '1' else
                           (others => '0');

    -- Output data process: handles execution of OUT instruction and of SR output when CPU is halted
    output_data_proc: process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                output_data <= (others => '0');
            elsif execute_out = '1' then
                output_data <= reg_file_read_data_a;
            elsif cpu_halted = '1' then
                output_data <= status_register;
            end if;
        end if;
    end process;  
    
    -- Status Register process
    status_register_proc: process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                -- At reset, the CPU becomes operational -> OP bit must be set
                status_register <= (SR_BIT_OP => '1', others => '0'); 
            else 
                -- Update flags based on ALU or MUL operations
                if execute_alu = '1' then 
                    if alu_opcode = OPCODE_ADD then
                        status_register(SR_BIT_Z)  <= alu_zero_flag;
                        status_register(SR_BIT_OF) <= alu_overflow_flag;
                    elsif alu_opcode = OPCODE_SHIFT then 
                        status_register(SR_BIT_SH) <= alu_shift_bit;
                    end if;
                elsif mul_done_reg = '1' then
                    status_register(SR_BIT_OF) <= mul_overflow_flag_reg;
                    status_register(SR_BIT_Z)  <= mul_zero_flag_reg;
                end if;
                
                -- Parallel update, otherwise if last instruction is ALU or MUL, cpu_halting
                -- would have no effect, therefore the SR will be first shown with OP bit to 1
                -- The or is not necessary as cpu_halted check is redundant: the cpu_halting
                -- correctly sets the bit to 0, and it will remain so until a reset. However,
                -- it is kept for clarity of the code and logic beneath. Removing it could optimize
                -- the logic further
                if cpu_halted = '1' or cpu_halting = '1' then
                    status_register(SR_BIT_OP) <= '0';
                end if;
            end if;
        end if;
    end process;

    -- Program Counter process
    program_counter_register_proc: process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                program_counter_register <= (others => '0');
            elsif pc_increment_enable = '1' then
                program_counter_register <= std_logic_vector(unsigned(program_counter_register) + 1);
            end if;
        end if;
    end process;

    pc_register_output <= program_counter_register;        

end Behavioral;