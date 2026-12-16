# Simulation Testbenches

This directory contains the Verilog testbenches used to verify the TinyML accelerator and the integrated RISC-V TinyML system.

## Testbenches

### 1. `tb_tinyml_accelerator.v`

Tests the standalone TinyML accelerator.

**Verification includes:**
- Loading input feature test vectors.
- Starting neural network inference.
- Checking output scores against expected values.
- Checking predicted classes.
- Running 10 test cases and reporting pass/fail results.

The testbench uses external test-vector and expected-output files.

### 2. `tb_riscv_tinyml_system.v`

Tests the integrated RISC-V CPU and TinyML accelerator system.

**Verification includes:**
- Monitoring CPU execution.
- Checking input feature register writes.
- Checking accelerator inference completion.
- Verifying predicted class retrieval.
- Verifying output score retrieval through the CPU register file.

The testbench performs four verification checks and reports the final simulation result.

## Simulation Environment

- HDL: Verilog
- FPGA Development Tool: Xilinx Vivado 2024.1
- Target FPGA: PYNQ-Z2 (XC7Z020)

## Notes

The standalone accelerator testbench requires external test-vector and expected-output files.

The integrated system testbench verifies the interaction between the RISC-V processor and TinyML accelerator.

Only the testbenches used in the project are included in this directory.
