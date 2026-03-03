library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.CPU_CONSTANTS.ALL;

entity RISC_CPU is
    Port (
        clk    : in  std_logic;
        rst    : in  std_logic;
        
        -- ROM communication
        instr  : in  std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
        pc     : out std_logic_vector(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);
        
        -- I/O
        input  : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
        output : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0)
    );
end RISC_CPU;

architecture Structural of RISC_CPU is
    
    -- =====================================
    -- Internal Signals notation: 
    -- - ctrl_ : from Control Unit
    -- - dp_   : from Data Path
    -- =====================================

    -- Datapath -> Control Unit PC register
    signal dp_pc_value : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
    -- Datapath -> Control Unit: notification for ending of MUL operation
    signal dp_mul_done : std_logic;

    -- Control Unit -> DataPath: Register File control
    signal ctrl_reg_file_read_addr_a  : std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
    signal ctrl_reg_file_read_addr_b  : std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
    signal ctrl_reg_file_write_enable : std_logic;
    signal ctrl_reg_file_write_addr   : std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
    -- Control Unit -> DataPath: ALU and MUL control
    signal ctrl_alu_opcode            : std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
    signal ctrl_fn_bit                : std_logic;
    signal ctrl_execute_alu           : std_logic;
    signal ctrl_start_mul             : std_logic;
    -- Control Unit -> Datapath: I/O and system status control
    signal ctrl_execute_in            : std_logic;
    signal ctrl_execute_out           : std_logic;
    signal ctrl_execute_rcsr          : std_logic;
    signal ctrl_write_mul_result      : std_logic;
    signal ctrl_cpu_halted            : std_logic;
    signal ctrl_cpu_halting           : std_logic;
    signal ctrl_pc_increment_enable   : std_logic;

    component ControlUnit
        Port (
            clk                   : in  std_logic;
            rst                   : in  std_logic;
            
            pc_in                 : in  std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0);
            instruction_in        : in  std_logic_vector(NUM_BITS_INSTRUCTION - 1 downto 0);
            mul_done              : in  std_logic;

            reg_file_read_addr_a  : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            reg_file_read_addr_b  : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            reg_file_write_enable : out std_logic;
            reg_file_write_addr   : out std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            
            alu_opcode            : out std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
            fn_bit                : out std_logic;
            execute_alu           : out std_logic;

            start_mul             : out std_logic;
            
            execute_in            : out std_logic;
            execute_out           : out std_logic;
            execute_rcsr          : out std_logic;
            write_mul_result      : out std_logic;
            
            cpu_halted            : out std_logic;
            cpu_halting           : out std_logic;
            pc_increment_enable   : out std_logic
        );
    end component;
    
    component DataPath
        Port (
            clk                    : in  std_logic;
            rst                    : in  std_logic;
            
            input_data             : in  std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
            output_data            : out std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);
            
            reg_file_read_addr_a   : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            reg_file_read_addr_b   : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            reg_file_write_enable  : in  std_logic;
            reg_file_write_addr    : in  std_logic_vector(NUM_BITS_REGISTER_ADDR - 1 downto 0);
            
            alu_opcode             : in  std_logic_vector(NUM_BITS_OPCODE - 1 downto 0);
            fn_bit                 : in  std_logic;
            execute_alu            : in  std_logic;

            start_mul              : in  std_logic;
            mul_done               : out std_logic;
            
            execute_in             : in  std_logic;
            execute_out            : in  std_logic;
            execute_rcsr           : in  std_logic;
            write_mul_result       : in  std_logic;
            
            cpu_halted             : in  std_logic;
            cpu_halting            : in  std_logic;
            pc_increment_enable    : in  std_logic;
            
            pc_register_output     : out std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0)
        );
    end component;
    
begin
      
    control_unit: ControlUnit
        port map (
            clk                   => clk,
            rst                   => rst,
            
            -- Inputs
            pc_in                 => dp_pc_value, -- From DataPath
            instruction_in        => instr,       -- From ROM
            mul_done              => dp_mul_done, -- From PipelinedMultiplier through Datapath

            -- Output commands to DataPath
            reg_file_read_addr_a  => ctrl_reg_file_read_addr_a,
            reg_file_read_addr_b  => ctrl_reg_file_read_addr_b,
            reg_file_write_enable => ctrl_reg_file_write_enable,
            reg_file_write_addr   => ctrl_reg_file_write_addr,
            
            alu_opcode            => ctrl_alu_opcode,
            fn_bit                => ctrl_fn_bit,
            execute_alu           => ctrl_execute_alu,
            
            start_mul             => ctrl_start_mul,

            execute_in            => ctrl_execute_in,
            execute_out           => ctrl_execute_out,
            execute_rcsr          => ctrl_execute_rcsr,
            write_mul_result      => ctrl_write_mul_result,
            
            cpu_halted            => ctrl_cpu_halted,
            cpu_halting           => ctrl_cpu_halting,
            pc_increment_enable   => ctrl_pc_increment_enable
        );
    
    data_path: DataPath
        port map (
            clk                    => clk,
            rst                    => rst,
            
            -- External I/O
            input_data             => input,
            output_data            => output,
            
            -- Input commands from Control Unit
            reg_file_read_addr_a   => ctrl_reg_file_read_addr_a,
            reg_file_read_addr_b   => ctrl_reg_file_read_addr_b,
            reg_file_write_enable  => ctrl_reg_file_write_enable,
            reg_file_write_addr    => ctrl_reg_file_write_addr,
            
            alu_opcode             => ctrl_alu_opcode,
            fn_bit                 => ctrl_fn_bit,
            execute_alu            => ctrl_execute_alu,
            start_mul              => ctrl_start_mul,

            execute_in             => ctrl_execute_in,
            execute_out            => ctrl_execute_out,
            execute_rcsr           => ctrl_execute_rcsr,
            write_mul_result       => ctrl_write_mul_result,

            cpu_halted             => ctrl_cpu_halted,
            cpu_halting            => ctrl_cpu_halting,
            pc_increment_enable    => ctrl_pc_increment_enable,
            
            -- Outputs to Control Unit
            mul_done               => dp_mul_done,
            pc_register_output     => dp_pc_value
        );
        
    -- Connect PC register value to ROM input address, by resizing
    -- to the correct dimension requested by ROM
    pc <= dp_pc_value(NUM_BITS_INSTRUCTION_ADDRESS - 1 downto 0);
end Structural;