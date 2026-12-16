# 2. System Architecture

## 2.1 Overview

RV-TMAC is an FPGA-based computing architecture that integrates a custom multicycle RISC-V processor with a hardware-accelerated TinyML neural network inference engine.

The architecture combines processor-based instruction execution with dedicated hardware computation to accelerate neural network inference.

The system is implemented as a unified hardware design using Verilog HDL and deployed on the PYNQ-Z2 FPGA development board.

The architecture consists of the following major components:

1. RISC-V Processor
2. Instruction ROM
3. Instruction Decoder
4. Register File
5. Arithmetic Logic Unit (ALU)
6. Memory-Mapped I/O (MMIO) Peripherals
7. TinyML Neural Network Accelerator
8. Pipelined MAC Unit

## 2.2 Top-Level Architecture

The top-level module of the design is `riscv_tinyml_fpga_top`.

It connects the RISC-V processor to the FPGA clock, reset and LED interfaces.

The internal hardware hierarchy is organized as follows:

```text
riscv_tinyml_fpga_top
    |
    +-- riscv_cpu
          |
          +-- instruction_rom
          |
          +-- instruction_decoder
          |
          +-- register_file
          |
          +-- alu
          |
          +-- mac_mmio
          |      |
          |      +-- mac_pipelined
          |
          +-- tinyml_mmio
                 |
                 +-- tinyml_accelerator
                        |
                        +-- mac_pipelined
```

The RISC-V processor acts as the central controller, while the TinyML accelerator performs the neural network computations.

## 2.3 RISC-V Processor Subsystem

The processor is implemented using a multicycle architecture.

Instruction execution is divided into five control states:

1. Fetch
2. Decode
3. Execute
4. Memory
5. Writeback

The processor uses an instruction ROM to obtain instructions and a register file to store general-purpose register values.

The ALU performs the arithmetic and logical operations required by instruction execution.

The processor also interacts with memory-mapped peripherals to transfer input data and control accelerator operations.

Detailed processor architecture is covered in `03_riscv_processor.md`.

## 2.4 Memory-Mapped I/O Subsystem

The processor communicates with the hardware peripherals using memory-mapped I/O.

Two MMIO peripherals are present in the design:

- MAC MMIO peripheral.
- TinyML MMIO peripheral.

The TinyML MMIO interface provides the processor with access to the neural network accelerator's input registers, control register, status register and output registers.

This interface allows the processor to initiate inference and retrieve the computed results using load and store instructions.

The detailed register mapping is covered in `06_mmio_interface.md`.

## 2.5 TinyML Accelerator Subsystem

The TinyML accelerator implements a feed-forward neural network with an 8-4-3 architecture.

It receives eight input features and performs computations across two neural network layers.

The hidden layer consists of four neurons, while the output layer consists of three neurons.

The accelerator performs:

- Weight multiplication.
- Accumulation.
- Bias addition.
- Fixed-point rounding.
- ReLU activation.
- Output score computation.
- Argmax classification.

The accelerator uses the pipelined MAC unit to perform its arithmetic operations.

Detailed accelerator functionality is covered in `04_tinyml_accelerator.md`.

## 2.6 Pipelined MAC Subsystem

The MAC engine is designed to accelerate the multiply-accumulate operations required by the neural network.

The implementation uses four parallel MAC lanes.

For each hidden neuron, the eight input features are processed as two groups of four:

- First group: Features 0–3.
- Second group: Features 4–7.

The partial results are combined and used with the corresponding bias to calculate the hidden-layer output.

The same MAC architecture is also used for output-layer computations.

Detailed MAC architecture and arithmetic behavior are covered in `05_pipelined_mac.md`.

## 2.7 Data Flow and Execution Sequence

The complete inference operation follows the sequence below.

### Step 1: Instruction Fetch

The RISC-V processor fetches an instruction from the instruction ROM.

### Step 2: Instruction Decode

The fetched instruction is decoded to determine the required operation and control signals.

### Step 3: Input Feature Loading

The processor writes eight input features into the TinyML accelerator's memory-mapped input registers.

### Step 4: Inference Initiation

The processor writes to the accelerator's start register to initiate neural network inference.

### Step 5: Neural Network Computation

The TinyML accelerator performs the hidden-layer and output-layer calculations using the pipelined MAC engine.

### Step 6: Completion Monitoring

The processor reads the accelerator status register and polls until the inference completion condition is detected.

### Step 7: Result Retrieval

After completion, the processor reads:

- Predicted class.
- Output score 0.
- Output score 1.
- Output score 2.

### Step 8: Continued Execution

The processor continues execution according to the instruction sequence stored in the instruction ROM.

## 2.8 Top-Level FPGA Interfaces

The top-level module exposes the following external interfaces:

| Interface | Function |
|---|---|
| CLK125MHZ | Main FPGA clock input |
| BTN | Push-button inputs, including active reset |
| LED | Status and debugging indicators |

The LED outputs provide visibility into processor activity, system heartbeat, accelerator completion and internal state information.

## 2.9 FPGA Implementation Platform

The complete design is implemented on the PYNQ-Z2 development board.

| Parameter | Specification |
|---|---|
| FPGA Device | XC7Z020-1CLG400 |
| FPGA Family | Zynq-7000 |
| Design Language | Verilog HDL |
| Development Environment | Vivado 2024.1 |
| Operating Frequency | 125 MHz |
| Debugging Instrument | Integrated Logic Analyzer |

The current RV-TMAC implementation operates entirely within the FPGA Programmable Logic (PL).

The Zynq Processing System (PS) is not integrated into the current design.

## 2.10 Summary

The RV-TMAC architecture demonstrates the integration of a custom multicycle RISC-V processor with a dedicated TinyML neural network accelerator.

The processor manages instruction execution and peripheral communication, while the accelerator performs neural network inference using a pipelined MAC architecture.

The modular hardware hierarchy allows the processor, accelerator, MAC engine and MMIO interfaces to be developed and verified as interconnected subsystems.
