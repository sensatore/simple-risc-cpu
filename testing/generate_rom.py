import json
import sys
import os
import shutil
from RISCAssembler import RISCAssembler
from VHDLGenerator import VHDLGenerator

if __name__ == '__main__':
    """
        Script to generate ROM starting from Assembly code,
        and to generate the package with inputs and expected 
        outputs of the specific test
    """
    
    if len(sys.argv) < 2:
        print("Usage: python assembler.py <test_file.json>")
        sys.exit(1)

    json_file = sys.argv[1]
    
    # Loading the json test file
    try:
        with open(json_file, 'r') as f:
            test_data = json.load(f)
    except FileNotFoundError:
        print(f"Error: Could not find input file {json_file}")
        sys.exit(1)

    # Cleaning the test name for safety
    raw_name = test_data.get('test_name', 'unknown_test')
    safe_test_name = "".join([c if c.isalnum() else "_" for c in raw_name])

    print(f"=== Assembling Test: {raw_name} ===")

    script_dir = os.path.dirname(os.path.abspath(__file__))
    # Base dir in which generated ROM and test data go
    base_gen_dir = os.path.join(script_dir, '..', 'tb', 'generated')

    # Specific dir for this test
    archive_dir = os.path.join(base_gen_dir, safe_test_name)

    # Active directory, which is included in the Modelsim project
    # to simulate from GUI
    active_dir = os.path.join(base_gen_dir, 'active_test')

    # Create Directories if they don't exist
    for d in [archive_dir, active_dir]:
        if not os.path.exists(d):
            os.makedirs(d)

    # Paths for the test specific dir
    rom_archive_path = os.path.join(archive_dir, 'ROM.vhd')
    tb_archive_path  = os.path.join(archive_dir, 'testbench_data.vhd')

    # Paths for the Active test directory
    rom_active_path = os.path.join(active_dir, 'ROM.vhd')
    tb_active_path  = os.path.join(active_dir, 'testbench_data.vhd')
    
    assembler = RISCAssembler()
    
    # Assemble
    try:
        machine_code = assembler.assemble_program(test_data['assembly'])
    except Exception as e:
        print(f"Assembly failed: {e}")
        sys.exit(1)
    
    
    # Generating files in the test specific dir
    VHDLGenerator.generate_rom_vhdl(machine_code, rom_archive_path)
    VHDLGenerator.generate_testbench_data(test_data, tb_archive_path)
    print(f"\n[Archive] Saved to: {archive_dir}")

    # Copying them to the Active test directory
    shutil.copyfile(rom_archive_path, rom_active_path)
    shutil.copyfile(tb_archive_path, tb_active_path)
    print(f"[Active]  Updated:  {active_dir}")
    print("          (Recompile files in this 'active_test' folder in tb/generated)")

    print(f"\nSUCCESS")