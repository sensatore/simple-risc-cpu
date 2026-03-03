# General purpose registers available
REGISTERS = {
    'R0': '00',
    'R1': '01',
    'R2': '10',
    'R3': '11'
}

# ISA definition
# The format field defines the registers the instruction needs (2 registers or 1 register for this case)
INSTRUCTIONS = {
    # MNEMONIC : { 'opcode': 3-bit,  'format': type,   'fn': 1-bit default }
    
    # Arithmetic / Logic (Two Operands)
    'ADD':  { 'opcode': '000', 'format': 'Ry,Rx', 'fn': '0' },
    'MUL':  { 'opcode': '001', 'format': 'Ry,Rx', 'fn': '0' },
    'MOV':  { 'opcode': '010', 'format': 'Ry,Rx', 'fn': '0' },
    'LSL':  { 'opcode': '011', 'format': 'Rx',    'fn': '0' },
    'LSR':  { 'opcode': '011', 'format': 'Rx',    'fn': '1' },
    
    # I/O & Control
    'IN':   { 'opcode': '101', 'format': 'Rx',    'fn': '0' },
    'OUT':  { 'opcode': '110', 'format': 'Rx',    'fn': '0' },
    'RCSR': { 'opcode': '111', 'format': 'Rx',    'fn': '0' }
}

# Default bits for unused fields (padding)
UNUSED_RX = '00'
UNUSED_RY = '00'
