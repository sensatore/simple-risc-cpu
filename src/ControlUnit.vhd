library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.all;

entity ControlUnit is
    Port (
        clk                   : in  std_logic;
        rst                   : in  std_logic;
        
        -- Program Counter current value and instruction currently fetched from ROM
        pc_in                 : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
        instruction_in        : in  std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
        -- Feedback signal from Datapath, to know when MUL is finished
        mul_done              : in  std_logic;

        -- Control signals to Datapath for Register File
        reg_file_read_addr_a  : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        reg_file_read_addr_b  : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        reg_file_write_enable : out std_logic;
        reg_file_write_addr   : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
        
        -- Control signals to Datapath for ALU operations
        alu_opcode            : out std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
        fn_bit                : out std_logic;
        execute_alu           : out std_logic;
        
        -- Control signal to Datapath to start a MUL
        start_mul             : out std_logic;

        -- Control signal to Datapath for register-write operations
        execute_in            : out std_logic;
        execute_rcsr          : out std_logic;
        write_mul_result      : out std_logic;

        -- Control signal to Datapath for OUT operation execution
        execute_out           : out std_logic;

        -- CPU Status Controls to DataPath
        cpu_halted            : out std_logic;
        cpu_halting           : out std_logic;
        pc_increment_enable   : out std_logic
    );
end ControlUnit;

architecture Behavioral of ControlUnit is

    -- State Machine register and next state holder signal
    type state_type is (RESET_STATE, FETCH, DECODE_EXECUTE, MUL_WAIT, MUL_WRITEBACK, HALTED);
    signal current_state_register : state_type;
    signal next_state             : state_type;

    -- Notifying Vivado to infer a FSM and to use automatic encoding for the state
    -- for possible optimizations
    attribute fsm_encoding : string;
    attribute fsm_encoding of current_state_register : signal is "auto";

    -- Instruction Register (IR)
    signal instruction_register : std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
    -- Command signal to write instruction coming from ROM into the register
    signal ir_write_enable      : std_logic;

    -- Aliases for decoding of the instructions, to extract the different values
    -- to help readability of code
    alias opcode : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0) 
                   is instruction_register(OPCODE_MSB downto OPCODE_LSB);
   
    alias rx     : std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0) 
                   is instruction_register(RX_MSB downto RX_LSB);

    alias ry     : std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0) 
                   is instruction_register(RY_MSB downto RY_LSB);

    alias fn     : std_logic 
                   is instruction_register(FN_INDEX);

    -- The address of the last instruction extended on the PC size 
    -- (in the base case, PC is 8 bits, ROM has 16 instructions, so 4 bits address)
    constant MAX_PC_ADDR : unsigned(NUM_BITS_REGISTERS - 1 downto 0) 
                     := to_unsigned(NUM_INSTRUCTIONS_ROM - 1, NUM_BITS_REGISTERS);

    -- Helper signal to detect ending of ROM instructions (no more fetch required)
    signal reached_last_instruction : std_logic;
begin

    -- Instruction Register process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                instruction_register <= (others => '0');
            elsif ir_write_enable = '1' then
                -- Writing instruction read from ROM into IR
                instruction_register <= instruction_in;
            end if;
        end if;
    end process;

    -- State machine register process
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                current_state_register <= RESET_STATE;
            else
                current_state_register <= next_state;
            end if;
        end if;
    end process;

    -- Default values: never changed inside the next process
    reg_file_read_addr_a <= rx;
    reg_file_read_addr_b <= ry; 
    alu_opcode           <= opcode; -- Nothing gets executed by the ALU
    fn_bit               <= fn;     -- unless it is enabled

    -- Overflow of Program Counter: last instruction has been fetched
    -- Equivalent optimization of: 
    --                       <= '1' when unsigned(pc_in) > MAX_PC_ADDR else '0';
    reached_last_instruction <= pc_in(NUM_BITS_INSTRUCTION_ADDRESS);

    -- Finite State Machine process
    process(current_state_register, opcode, rx, ry, reached_last_instruction, mul_done)
    begin   
        -- Control signals defaults
        ir_write_enable       <= '0';
        pc_increment_enable   <= '0';
        cpu_halted            <= '0';
        cpu_halting           <= '0';
        reg_file_write_enable <= '0';
        execute_alu           <= '0';
        start_mul             <= '0';
        execute_in            <= '0';
        execute_out           <= '0';
        execute_rcsr          <= '0';
        write_mul_result      <= '0';

        -- Default to rx, to which the majority of the operations write
        reg_file_write_addr   <= rx;
        
        -- State Machine logic
        case current_state_register is

            when RESET_STATE =>
                next_state <= FETCH;

            when FETCH =>
                -- Commanding the reading of the next instruction from the ROM into IR
                ir_write_enable     <= '1';
                pc_increment_enable <= '1';
                next_state          <= DECODE_EXECUTE;

            when DECODE_EXECUTE =>

                if reached_last_instruction = '1' then
                    -- Instructions finished: stop prefetching and go halted
                    ir_write_enable     <= '0';
                    pc_increment_enable <= '0';
                    cpu_halting         <= '1';
                    next_state          <= HALTED;
                else
                    -- Prefetch
                    ir_write_enable     <= '1';
                    pc_increment_enable <= '1';
                    next_state          <= DECODE_EXECUTE;
                end if;

                case opcode is
                    -- Non ALU instructions
                    when OPCODE_RCSR => 
                        execute_rcsr          <= '1';
                        reg_file_write_enable <= '1';

                    when OPCODE_IN =>
                        execute_in            <= '1';
                        reg_file_write_enable <= '1';

                    when OPCODE_OUT =>
                        execute_out           <= '1';

                    -- ALU instructions
                    when OPCODE_MOV | OPCODE_ADD =>
                        execute_alu           <= '1';
                        reg_file_write_enable <= '1';
                        reg_file_write_addr   <= ry;

                    when OPCODE_SHIFT =>
                        execute_alu           <= '1';
                        reg_file_write_enable <= '1';

                    -- MUL instruction
                    when OPCODE_MUL =>
                        start_mul  <= '1';
                        -- We cannot prefetch here, or the IR would be overwritten and in the next
                        -- cycle we would start executing the next instruction while the MUL is still
                        -- not completed: we need to stall the pipeline
                        ir_write_enable     <= '0';
                        pc_increment_enable <= '0';
                        -- In the case MUL is the last instruction, we cannot go in the HALTED state, 
                        -- because MUL execution takes several cycles, so we must wait until it's finished
                        cpu_halting <= '0';
                        next_state  <= MUL_WAIT;

                    when others =>
                        -- Invalid instruction, we halt the system preventively
                        -- Disabling prefetching is not strictly necessary as the CPU will halt anyway,
                        -- but it may be useful for future extensions in which one may want to know which
                        -- invalid instruction caused the halting
                        ir_write_enable     <= '0';
                        pc_increment_enable <= '0';
                        cpu_halting         <= '1';
                        next_state          <= HALTED;
                end case;

            when MUL_WAIT =>
                start_mul <= '0';
                if mul_done = '1' then
                    next_state <= MUL_WRITEBACK;
                else 
                    -- Still waiting for MUL to finish
                    next_state <= MUL_WAIT;
                end if;

            when MUL_WRITEBACK =>
                -- MUL has finished: we command Datapath to write the result
                -- in the Register File
                write_mul_result      <= '1';
                reg_file_write_enable <= '1';
                reg_file_write_addr   <= ry;

                if reached_last_instruction = '1' then
                    cpu_halting <= '1';
                    next_state <= HALTED;
                else
                    -- Prefetch and resume normal operations
                    ir_write_enable <= '1';
                    pc_increment_enable <= '1';
                    next_state <= DECODE_EXECUTE;
                end if;

            when HALTED =>
                -- Provide Status Register as output 
                cpu_halted <= '1';
                next_state <= HALTED; -- Lock CPU until Reset
        end case;
    end process;

end Behavioral;