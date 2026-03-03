import re
import sys
from typing import List
import isa_config as ISA

class RISCAssembler:
    """Assembler: converts assembly code to machine-code (in bits)"""
    
    def __init__(self):
        self.machine_code = []

    def parse_register(self, reg: str) -> str:
        """
            Finds register index given the Assembly register name
            e.g., R0 -> 00, R1->01
         """
        reg = reg.strip().upper()
        if reg not in ISA.REGISTERS:
            raise ValueError(f"Invalid register: {reg}")
        return ISA.REGISTERS[reg]

    def assemble_instruction(self, line: str) -> str:
        """Assemble a single line (one instruction)"""
        line = line.strip()

        # Split by commas or whitespace (handles "ADD R1, R0" and "ADD R1 R0")
        # for flexibility
        parts = re.split(r'[,\s]+', line)
        # Mnemonic of the instruction
        mnemonic = parts[0].upper()

        if mnemonic not in ISA.INSTRUCTIONS:
            raise ValueError(f"Unknown instruction: {mnemonic}")

        # Get instruction definition
        binary_instruction = ISA.INSTRUCTIONS[mnemonic]
        opcode = binary_instruction['opcode']
        format = binary_instruction['format']
        fn = binary_instruction['fn']

        # Default fields
        rx = ISA.UNUSED_RX
        ry = ISA.UNUSED_RY

        # Parsing the instruction based on the format of the read instruction
        try:
            if format == 'Ry,Rx': # Two operands instruction
                # Expecting: OPCODE Dest, Source
                if len(parts) != 3:
                    raise ValueError(f"Expected 2 operands for {mnemonic}, got {len(parts)-1}")
                ry = self.parse_register(parts[1]) # Destination
                rx = self.parse_register(parts[2]) # Source
            
            elif format == 'Rx':
                # Expecting: OPCODE Source/Dest
                if len(parts) != 2:
                    raise ValueError(f"Expected 1 operand for {mnemonic}, got {len(parts)-1}")
                rx = self.parse_register(parts[1])
            
            else:
                raise ValueError(f"Unknown instruction format")

        except IndexError:
             raise ValueError(f"Missing operands in instruction: {line}")

        # Assemble the machine code instruction: Opcode + Rx + Ry + Fn
        binary_string = f"{opcode}{rx}{ry}{fn}"
        return binary_string

    def assemble_program(self, assembly_lines: List[str]) -> List[str]:
        self.machine_code = []
        
        for i, line in enumerate(assembly_lines):
            line = line.strip()
            
            if not line:
                continue # Skip empty lines

            try:
                binary_str = self.assemble_instruction(line)
                # Convert Binary String to Hex
                hex_str = f"{int(binary_str, 2):02X}"
                self.machine_code.append(hex_str)
            except ValueError as e:
                print(f"Error on line {i+1} ('{line}'): {e}")
                sys.exit(1)

        padding_asm = "MOV R0, R0"
        try:
            # Assembling of the padding instruction
            pad_bin = self.assemble_instruction(padding_asm)
            pad_hex = f"{int(pad_bin, 2):02X}"
        except ValueError as e:
            print(f"Critical Error: Could not assemble padding instruction '{padding_asm}': {e}")
            sys.exit(1)

        # Pad with the calculated hex code up to ROM size (16) if necessary
        while len(self.machine_code) < 16:
            self.machine_code.append(pad_hex)
            
        return self.machine_code
