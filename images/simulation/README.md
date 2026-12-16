# Simulation Results

This directory contains simulation waveforms and verification results for the **RV-TMAC (RISC-V Based TinyML Neural Network Inference and MAC Acceleration Engine)**.

The simulations were performed using Verilog testbenches to verify the functionality of the TinyML accelerator and its integration with the custom RISC-V processor.

## Simulation Screenshots

### 1. Standalone TinyML Accelerator Simulation

**File:** `accelerator_simulation.png`

<img width="758" height="443" alt="Screenshot 2026-12-16 214734" src="https://github.com/user-attachments/assets/e715be5e-979c-42b9-a9f5-aa3f5049d24d" />


Shows the standalone TinyML accelerator operating as the top-level simulation module.

The waveform includes:
- Clock, reset and start signals.
- 128-bit input feature bus.
- Predicted class output.
- Three neural network output scores.
- Busy and done status signals.
- Test vectors and expected output data.

This simulation verifies the accelerator's inference operation independently of the RISC-V processor.

### 2. RISC-V CPU and TinyML Accelerator Integration

**File:** `system_simulation.png`

<img width="761" height="442" alt="image" src="https://github.com/user-attachments/assets/ffd95007-0102-46a1-8ce9-82d6ff53d941" />


Shows the interaction between the custom RISC-V CPU and the TinyML accelerator.

The simulation demonstrates the processor communicating with the accelerator through its memory-mapped interface, initiating inference and retrieving the computation results.

### 3. Simulation Verification Results

**File:** `simulation_results.png`

<img width="771" height="435" alt="image" src="https://github.com/user-attachments/assets/30af2d97-5df1-4e44-8b2c-7018921f2564" />


Contains the simulation console output showing testbench execution and verification results.

### 4. ILA Inference Completion

**File:** `ila_inference_done.png`

<img width="754" height="440" alt="image" src="https://github.com/user-attachments/assets/8d29f4aa-e2fb-459d-90eb-18180b01027d" />


Shows the Integrated Logic Analyzer waveform captured from the FPGA implementation, demonstrating inference completion and associated hardware signals.

## Verification Overview

The simulation environment is used to verify:

- Input feature loading.
- Neural network inference execution.
- MAC-based arithmetic operations.
- Output score generation.
- Predicted class generation.
- Accelerator busy and completion signals.
- CPU and accelerator integration.

## Tools Used

- AMD Vivado 2024.1
- Verilog HDL
- Vivado XSIM Simulator



