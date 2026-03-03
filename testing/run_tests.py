"""
Automated CPU Test Runner
Requires: Python 3.6+, ModelSim (vcom, vsim in PATH)
"""

import os
import sys
import subprocess
import json
import shutil
from pathlib import Path
from typing import List, Dict, Optional

class CPUTestRunner:
    def __init__(self, 
                 test_dir     : str = "tests",
                 src_dir      : str = "src", 
                 tb_dir       : str = "tb",
                 work_dir     : str = "work",
                 output_dir   : str = "test_output",
                 generated_dir: str = "tb/generated/active_test"):
        
        self.test_dir      = Path(test_dir)
        self.src_dir       = Path(src_dir)
        self.tb_dir        = Path(tb_dir)
        self.work_dir      = Path(work_dir)
        self.output_dir    = Path(output_dir)
        self.generated_dir = Path(generated_dir)
        self.results = []
        # Flag to clean testing work Modelsim directory
        self.cleanup_after = True  
        
    def cleanup_work(self):
        """Clean up test work directory"""
        if self.work_dir.exists():
            print(f"Cleaning up {self.work_dir}...")
            shutil.rmtree(self.work_dir)
            print("Cleanup complete")
        files_to_remove = ["modelsim.ini", "transcript"]
        
        for file_name in files_to_remove:
            file_path = Path(file_name)
            if file_path.exists():
                try:
                    os.remove(file_path)
                    print(f"Removed artifact: {file_name}")
                except Exception as e:
                    print(f"Warning: Could not remove {file_name} ({e})")

    def check_requirements(self) -> bool:
        """
            Check if all requirements for the execution of 
            the script are met
        """
        print("Checking requirements...")
        
        # Python version
        if sys.version_info < (3, 6):
            print("Python 3.6+ required")
            return False
        
        # ModelSim in System PATH
        if shutil.which("vcom") is None:
            print("ModelSim 'vcom' not found in PATH")
            return False
        
        if shutil.which("vsim") is None:
            print("ModelSim 'vsim' not found in PATH")
            return False
        
        # Test directory
        if not self.test_dir.exists():
            print(f"Test directory not found: {self.test_dir}")
            return False
                        
        print("All requirements met\n")
        return True
        
    def find_all_tests(self) -> List[Path]:
        """Find all JSON test files"""
        tests = sorted(self.test_dir.glob("*.json"))
        print(f"Found {len(tests)} test file(s):")
        for t in tests:
            print(f"  - {t.name}")
        print()
        return tests
    
    def generate_rom_and_testbench_data(self, test_file: Path) -> Optional[Path]:
        """Generate ROM and testbench data package from JSON test file"""
        print(f"  [1/4] Generating ROM package...")
                
        try:
            result = subprocess.run(
                ["python", "testing/generate_rom.py", str(test_file)],
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode != 0:
                print(f"    ✗ ROM generation failed:")
                print(f"      {result.stderr}")
                return None
            
            rom_file = self.generated_dir / "ROM.vhd"
            if not rom_file.exists():
                print(f"ROM file not created: {rom_file}")
                return False

            tb_data_file = self.generated_dir / "testbench_data.vhd"
            if not tb_data_file.exists():
                print(f"Testbench data not created: {tb_data_file}")
                return False
                
            print(f"ROM and testbench data generated successfully")
            return True
            
        except subprocess.TimeoutExpired:
            print(f"Generation timed out")
            return False
        except Exception as e:
            print(f"Error: {e}")
            return False            
            
    def create_work_library(self) -> bool:
        """
            Create ModelSim ausiliary work library
            Does not overwrite original work library
        """
        if self.work_dir.exists():
            # Clean existing auxiliary work directory
            shutil.rmtree(self.work_dir)
        
        # Creation of the auxiliary work directory
        subprocess.run(["vlib", self.work_dir.as_posix()], capture_output=True)
        
        # Mapping this new library to the work library logically
        # This creates/updates modelsim.ini in the current directory
        # to ensure Modelsim sees this linking (needed for vsim later)
        result = subprocess.run(
            ["vmap", "work", self.work_dir.resolve().as_posix()],
            capture_output=True, text=True
        )
        return result.returncode == 0
        
    def compile_vhdl_files(self) -> bool:
        print(f"  [2/4] Compiling VHDL files...")
        
        files_to_compile = [
            self.src_dir       / "CPU_CONSTANTS.vhd",
            self.src_dir       / "ALU.vhd",
            self.src_dir       / "PipelinedMultiplier.vhd",
            self.src_dir       / "RegisterFile.vhd",
            self.src_dir       / "DataPath.vhd",
            self.src_dir       / "ControlUnit.vhd",
            self.src_dir       / "RISC_CPU.vhd",
            self.generated_dir / "ROM.vhd", # ROM loaded with assembly
            self.src_dir       / "CPU_ROM_Wrapper.vhd",
            self.generated_dir / "testbench_data.vhd",
            self.tb_dir        / "testbench.vhd"
        ]

        for vhdl_file in files_to_compile:
            if not vhdl_file.exists():
                print(f"Error: File not found at {vhdl_file.as_posix()}")
                return False
            
            # Thanks to the logical mapping of before, we can now use
            # directly work as the library, simplifying command execution
            result = subprocess.run(
                ["vcom", "-work", "work", "-2008", vhdl_file.as_posix()],
                capture_output=True, text=True
            )
            if result.returncode != 0:
                print(f"    ✗ Fail: {vhdl_file.name}\n{result.stdout}")
                return False
                            
        print(f"Compiled all files successfully")
        return True
    
    def run_simulation(self, test_name: str) -> Optional[str]:
        """Run ModelSim simulation"""
        print(f"  [3/4] Running simulation...")
                
        try:
            cmd = [
                "vsim", 
                "-c",                      # Specifies simulation is via command line and not GUI
                "-quiet",                  # Suppresses all initial bloat messages
                "-t", "1ns",               # Simulation time resolution
                "work.CPU_TB",             # Testbench to run 
                "-do", "run -all; quit -f" # Run simulation and exit when ended
            ]
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                timeout=60
            )

            print(f"Simulation completed")
            return result.stdout
            
        except subprocess.TimeoutExpired:
            print(f"Simulation timed out (>60s)")
            return None
        except Exception as e:
            print(f"Simulation error: {e}")
            return None
    
    def parse_results(self, sim_output: Optional[str]) -> tuple:
        """Parses the simulation results"""

        if sim_output is None:
            return "ERROR", "Simulation failed to run"
        
        # Convert output to uppercase for default match
        output_upper = sim_output.upper()
        
        if "ALL TESTS PASSED" in output_upper:
            return "PASS", "All checks passed successfully"
            
        if "FAIL" in output_upper:
            for line in sim_output.split('\n'):
                if "FAIL" in line.upper() and "EXPECTED" in line.upper():
                    clean_line = line.lstrip('# ').strip()
                    return "FAIL", clean_line
            return "FAIL", "Test failed (check log for details)"            

        if "ERROR" in output_upper:
            return "ERROR", "ModelSim reported a simulation error"
            
        return "Could not determine test result from log, some errors might have occurred"
    
    def run_single_test(self, test_file: Path) -> Dict:
        test_name = test_file.stem
        
        print(f"\n{'='*70}")
        print(f"TEST: {test_name}")
        print(f"{'='*70}")
        
        # Generating ROM with assembly loaded and test data
        if not self.generate_rom_and_testbench_data(test_file):
            return {
                "name": test_name,
                "status": "GEN_ERROR",
                "message": "ROM/testbench generation failed"
            }
                
        if not self.create_work_library():
            return {
                "name": test_name,
                "status": "COMPILE_ERROR",
                "message": "Work library creation failed"
            }
        
        if not self.compile_vhdl_files():
            return {
                "name": test_name,
                "status": "COMPILE_ERROR",
                "message": "VHDL compilation failed"
            }
                
        sim_output = self.run_simulation(test_name)
        status, message = self.parse_results(sim_output)
        print(f"  [4/4] Result: {status}")
        
        # Save simulation output as a log for manual processing
        self.output_dir.mkdir(exist_ok=True)
        log_file = self.output_dir / f"{test_name}.log"
        if sim_output:
            with open(log_file, 'w') as f:
                f.write(sim_output)
            print(f"Log saved: {log_file}")
        
        return {
            "name": test_name,
            "status": status,
            "message": message,
            "log_file": str(log_file) if sim_output else None
        }
        
    def run_all_tests(self):
        try:
            if not self.check_requirements():
                print("\n✗ Requirements not met. Exiting.")
                sys.exit(1)
            
            test_files = self.find_all_tests()
            if not test_files:
                print(f"No test files found in {self.test_dir}")
                return
            
            for test_file in test_files:
                result = self.run_single_test(test_file)
                self.results.append(result)
            
            self.print_summary()
            
        finally:
            if self.cleanup_after:
                self.cleanup_work()
    
    def print_summary(self):
        """Print test results summary"""
        print(f"\n{'='*70}")
        print("TEST SUMMARY")
        print(f"{'='*70}")
        
        passed = sum(1 for r in self.results if r["status"] == "PASS")
        failed = sum(1 for r in self.results if r["status"] == "FAIL")
        errors = sum(1 for r in self.results if r["status"] not in ["PASS", "FAIL"])
        
        for result in self.results:
            status_symbol = {
                "PASS": "✓",
                "FAIL": "✗",
                "ERROR": "✗",
                "GEN_ERROR": "✗",
                "COMPILE_ERROR": "✗",
                "UNKNOWN": "?"
            }.get(result["status"], "?")
            
            status_color = {
                "PASS": "\033[92m",          # Green
                "FAIL": "\033[91m",          # Red
                "ERROR": "\033[91m",         # Red
                "GEN_ERROR": "\033[91m",     # Red
                "COMPILE_ERROR": "\033[91m", # Red
                "UNKNOWN": "\033[93m"        # Yellow
            }.get(result["status"], "")
            reset_color = "\033[0m"
            
            print(f"  {status_color}[{status_symbol}]{reset_color} "
                  f"{result['name']:30s} {result['status']:15s} "
                  f"{result.get('message', '')}")
        
        # Print statistics
        print(f"\n{'='*70}")
        total = len(self.results)
        pass_rate = (passed / total * 100) if total > 0 else 0
        
        print(f"Total: {total} | Passed: {passed} | Failed: {failed} | Errors: {errors}")
        print(f"Pass Percentage: {pass_rate:.1f}%")
        print(f"{'='*70}\n")
        
        # Saving JSON recapping all the results
        results_file = self.output_dir / "test_results.json"
        with open(results_file, 'w') as f:
            json.dump(self.results, f, indent=2)
        print(f"Detailed results saved to: {results_file}\n")
        
def main():
    import argparse

    script_dir = Path(__file__).resolve().parent
    
    parser = argparse.ArgumentParser(description="CPU Test Automation")
    parser.add_argument("--test-dir", default=str(script_dir / "tests"), 
                        help="Test directory")
    parser.add_argument("--src-dir", default=str(script_dir.parent / "src"), 
                        help="Source directory")
    parser.add_argument("--tb-dir", default=str(script_dir.parent / "tb"), 
                        help="Testbench directory")
    parser.add_argument("--work-dir", default=str(script_dir / "test_work"),
                        help="ModelSim work directory for testing")
    parser.add_argument("--output-dir", default=str(script_dir / "test_output"), 
                        help="Output directory")
    parser.add_argument("--generated-dir", default=str(script_dir.parent / "tb" / "generated" / "active_test"),
                        help="Generated files directory (ROM and testbench_data)")
    
    args = parser.parse_args()

    runner = CPUTestRunner(
        test_dir=args.test_dir,
        src_dir=args.src_dir,
        tb_dir=args.tb_dir,
        work_dir=args.work_dir,
        output_dir=args.output_dir,
        generated_dir=args.generated_dir
    )
    
    runner.run_all_tests()

if __name__ == "__main__":
    main()