from typing import List, Dict

class VHDLGenerator:
    """Handles generation of ROM and Testbench Data VHDL files"""

    # Cycle counts per instruction type
    RESET_OVERHEAD = 2  # Reset -> Fetch -> Decode
    CYCLES_NORMAL  = 1  # Normal instructions cycles count to be executed
    CYCLES_MUL     = 6  # Total MUL execution cycles
    OUTPUT_LATENCY = 1  # Latency of OUT instruction
    ROM_SIZE       = 16 # Number of instructions in the ROM

    @staticmethod
    def generate_rom_vhdl(machine_code: List[str], output_file: str):
        vhdl = f"""library IEEE;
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
"""
        # Writing the assembled code into the ROM
        for i, code in enumerate(machine_code):
            vhdl += f'        {i:2d} => x"{code}"'
            if i < len(machine_code) - 1:
                vhdl += ','
            vhdl += f'  -- Address {i}\n'
        
        vhdl += """    );

begin
    data <= MEMORY(to_integer(unsigned(address)));
end Behavioral;
"""
        
        with open(output_file, 'w') as f:
            f.write(vhdl)
        
        print(f"Generated ROM: {output_file}")


    @staticmethod
    def _calculate_instruction_cycles(assembly_lines: List[str]) -> List[Dict]:
        """
        For each instruction, computes beginning and ending execution cycles
        Returns list of dicts: {index, mnemonic, start_cycle, end_cycle}
        """
        instruction_info = []
        # The cycle from which we start executing
        current_cycle = VHDLGenerator.RESET_OVERHEAD
        
        for idx, line in enumerate(assembly_lines):
            clean_line = line.split('#')[0].strip().upper()
            if not clean_line:
                continue
            
            # Extract mnemonic (first word)
            parts = clean_line.split()
            if not parts:
                continue
            mnemonic = parts[0]
            
            # Determine cycle count for this instruction
            if mnemonic == "MUL":
                cycles = VHDLGenerator.CYCLES_MUL
            else:
                cycles = VHDLGenerator.CYCLES_NORMAL
            
            info = {
                'index': idx,
                'mnemonic': mnemonic,
                'start_cycle': current_cycle,
                'end_cycle': current_cycle + cycles - 1
            }
            instruction_info.append(info)
            
            current_cycle += cycles
        
        return instruction_info


    @staticmethod
    def generate_testbench_data(test_data: dict, output_file: str):
        assembly_lines = test_data.get('assembly', [])
        
        # Calculate cycle timing for all instructions
        instruction_info = VHDLGenerator._calculate_instruction_cycles(assembly_lines)
        
        # Calculate total execution time
        last_instr = instruction_info[-1]
        # Including a buffer of 3 cycles for safety
        total_cycles = last_instr['end_cycle'] + 3 

        vhdl = f"""library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.CPU_CONSTANTS.all;

package TB_EXPECTED is
    -- Test name: {test_data['test_name']}
    -- Description: {test_data.get('description', 'N/A')}
    
    constant END_EXECUTION : natural := {total_cycles};

    -- Input stimuli
    type input_stimulus_t is record
        cycle : natural;
        value : std_logic_vector(NUM_BITS_INPUT - 1 downto 0);
    end record;
    
    type input_array_t is array (natural range <>) of input_stimulus_t;
    
"""
        # Find IN and OUT instructions with their cycle timings
        in_instructions = [info for info in instruction_info if info['mnemonic'] == 'IN']
        out_instructions = [info for info in instruction_info if info['mnemonic'] == 'OUT']

        # Generating the input array
        inputs_list = test_data.get('inputs', [])
        if len(inputs_list) != len(in_instructions):
            raise ValueError(f"Mismatch: {len(in_instructions)} 'IN' instructions found, but {len(inputs_list)} input values provided.")
        
        if inputs_list:
            vhdl += f"    constant NUM_INPUTS : natural := {len(inputs_list)};\n"
            vhdl +=  "    constant INPUT_STIMULI : input_array_t(0 to NUM_INPUTS - 1) := (\n"
            
            for i, input_value in enumerate(inputs_list):
                input_instruction_info = in_instructions[i]
                # Input must be available during DECODE_EXECUTE stage (start_cycle + 1)
                input_instruction_cycle = input_instruction_info['start_cycle']
                instruction_idx = input_instruction_info['index']

                input_hex_value = input_value.replace('0x', '')
                
                vhdl += f'        {i} => (cycle => {input_instruction_cycle}, value => x"{input_hex_value}")' 
                if i < len(inputs_list) - 1:
                    vhdl += ','
                vhdl += f' -- IN at Instruction {instruction_idx} (Cycle {input_instruction_cycle})\n'
                
            vhdl += "    );\n\n"
        else:
            # No IN in the test
            vhdl += "    constant NUM_INPUTS : natural := 0;\n"
            # 0 to -1 to create an empty array
            vhdl += "    constant INPUT_STIMULI : input_array_t(0 to -1) := (others => (cycle => 0, value => (others => '0')));\n\n"

        # Generating the expected outputs array
        expected_section = test_data.get('expected', {})
        expected_output_values = expected_section.get('output_stages', [])
        if len(expected_output_values) != len(out_instructions):
            raise ValueError(f"Mismatch: Found {len(out_instructions)} 'OUT' instructions but {len(expected_output_values)} output_stages in JSON.")
        
        if expected_output_values:
            vhdl += f"    constant NUM_OUTPUT_CHECKS : natural := {len(expected_output_values)};\n"  
            vhdl +=  "    type output_check_t is record\n"
            vhdl +=  "        cycle : natural;\n"
            vhdl +=  "        value : std_logic_vector(NUM_BITS_OUTPUT - 1 downto 0);\n"
            vhdl +=  "    end record;\n"
            vhdl +=  "    type output_check_array_t is array (natural range <>) of output_check_t;\n"
            vhdl +=  "    constant OUTPUT_CHECKS : output_check_array_t(0 to NUM_OUTPUT_CHECKS - 1) := (\n" 
            
            for i, check in enumerate(expected_output_values):
                out_info = out_instructions[i]
                # Output appears after instruction completes + OUTPUT_LATENCY
                # (1 clock due to the register)
                output_cycle = out_info['end_cycle'] + VHDLGenerator.OUTPUT_LATENCY
                instr_idx = out_info['index']

                output_hex_value = check['value'].replace('0x', '')
                
                vhdl += f'        {i} => (cycle => {output_cycle}, value => x"{output_hex_value}")' 
                
                if i < len(expected_output_values) - 1:
                    vhdl += ','
                vhdl += f' -- OUT at Instr {instr_idx} (Cycle {output_cycle})\n'
            
            vhdl += "    );\n"
        else:
            # No OUT in the test
            vhdl += "    constant NUM_OUTPUT_CHECKS : natural := 0;\n"
            # 0 to -1 to create an empty array
            vhdl += "    constant OUTPUT_CHECKS : output_check_array_t(0 to -1) := (others => (cycle => 0, value => (others => '0')));\n\n"

                
        if 'sr_final' in expected_section:
            val = expected_section['sr_final'].replace('0x', '')
            vhdl += f'    constant ENABLE_FINAL_SR_CHECK : boolean := true;\n'
            vhdl += f'    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := x"{val}";\n'
        else:
            vhdl += f'    constant ENABLE_FINAL_SR_CHECK : boolean := false;\n'
            vhdl += f'    constant EXPECTED_SR_FINAL : std_logic_vector(NUM_BITS_REGISTERS - 1 downto 0) := (others => \'0\');\n'
        
        vhdl += "\nend package TB_EXPECTED;\n"
        
        with open(output_file, 'w') as f:
            f.write(vhdl)
        
        print(f"Generated testbench data: {output_file}")
        