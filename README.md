# RV-TMAC
### RISC-V Based TinyML Neural Network Inference and MAC Acceleration Engine

RV-TMAC is a custom FPGA-based computing architecture that integrates a multicycle RISC-V processor with a hardware-accelerated TinyML neural network inference engine and a pipelined Multiply-Accumulate (MAC) unit.

The system is implemented using Verilog HDL and deployed on the AMD/Xilinx PYNQ-Z2 development board, featuring the Zynq-7000 XC7Z020 FPGA.

The primary objective is to explore the integration of a custom processor architecture with specialized hardware acceleration for computationally intensive neural network operations.

---

## 1. Project Overview

Machine learning inference involves repeated multiply-accumulate operations, which can become computationally expensive when executed entirely in software.

RV-TMAC addresses this by integrating a custom RISC-V processor with a dedicated hardware accelerator.

The RISC-V processor handles instruction execution and system control, while the TinyML accelerator performs neural network computations using a pipelined MAC architecture.

The design demonstrates how a processor and a specialized accelerator can work together to execute a low-complexity neural network on an FPGA.

## 2. Key Features

- Custom multicycle RISC-V processor.
- Five-stage control sequence: Fetch, Decode, Execute, Memory and Writeback.
- Memory-mapped I/O (MMIO) interface for accelerator communication.
- Hardware-accelerated TinyML neural network inference.
- 8-input, 4-hidden-neuron, 3-output neural network architecture.
- Four-lane pipelined MAC computation.
- Fixed-point arithmetic with signed rounding and saturation.
- ReLU activation and output argmax classification.
- FPGA implementation and hardware debugging using Vivado and Integrated Logic Analyzer (ILA).

## 3. System Architecture

### System Architecture Diagram

![RV-TMAC System Architecture](images/architecture/system_architecture.png)


The architecture consists of three primary computational components:

1. RISC-V Processor
2. TinyML Neural Network Accelerator
3. Pipelined MAC Engine

### Hardware Hierarchy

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

### RISC-V CPU Architecture

![RISC-V CPU Architecture](images/architecture/cpu_architecture.png)

### Processing Flow

```text
       Instruction ROM
              |
              v
       RISC-V Processor
              |
              v
        MMIO Interface
              |
              v
      TinyML Accelerator
              |
              v
       Pipelined MAC
              |
              v
       Neural Network
              |
              v
       Output Scores
              |
              v
       Argmax Class
```

## 4. Neural Network Architecture

The accelerator implements a feed-forward neural network with the following structure:

```text
Input Layer       Hidden Layer       Output Layer

  8 Features  --->  4 Neurons  --->  3 Outputs
```

The network performs:

- Weighted sum computation.
- Bias addition.
- Fixed-point rounding.
- ReLU activation in the hidden layer.
- Output-layer computation.
- Argmax-based classification.

The neural network uses trained or predefined fixed-point parameters stored in memory initialization files.

The current implementation uses demonstration weights for functional verification.

## 5. Pipelined MAC Architecture

### TinyML Accelerator Architecture

![TinyML Accelerator](images/architecture/tinyml_accelerator.png)

### Four-Lane Pipelined MAC Architecture

![Pipelined MAC](images/architecture/mac_pipeline.png)


The Multiply-Accumulate engine is designed to accelerate the arithmetic operations required by the neural network.

The implementation uses four parallel MAC lanes.

For each hidden neuron, the eight input features are divided into two groups:

```text
MAC Lane Group 1: Features 0–3
MAC Lane Group 2: Features 4–7

         |              |
         v              v
       MAC 0          MAC 1
         |              |
         +------+-------+
                |
                v
          Accumulation
                |
                v
           Bias Addition
                |
                v
          Fixed-Point Output
```

This architecture allows multiple multiply-accumulate operations to be performed in parallel.

## 6. Memory-Mapped Interface

The RISC-V processor communicates with the TinyML accelerator through a memory-mapped register interface.

| Address | Function |
|---|---|
| 0x2000–0x201C | Eight input feature registers |
| 0x2020 | Inference start register |
| 0x2024 | Accelerator status register |
| 0x2028 | Predicted class |
| 0x202C | Output score 0 |
| 0x2030 | Output score 1 |
| 0x2034 | Output score 2 |

Each input feature occupies one 32-bit memory-mapped word, with the feature represented as a signed 16-bit value.

The processor writes the input features, initiates inference, polls the accelerator status and retrieves the classification results.

## 7. FPGA Platform and Tools

| Parameter | Specification |
|---|---|
| FPGA Board | PYNQ-Z2 |
| FPGA Device | XC7Z020-1CLG400 |
| FPGA Family | Zynq-7000 |
| HDL | Verilog |
| Design Tool | AMD Vivado 2024.1 |
| Operating Frequency | 125 MHz |
| Debugging | Integrated Logic Analyzer (ILA) |

## Hardware Demonstration

The RV-TMAC design was deployed on the PYNQ-Z2 FPGA development board.

<img width="576" height="768" alt="image" src="https://github.com/user-attachments/assets/05b31787-2078-4e2a-bccb-e06537149044" />

### Hardware Setup

<img width="574" height="633" alt="image" src="https://github.com/user-attachments/assets/a82533cb-7842-4dc0-af8b-bd9321ebaab8" />

## 8. Functional Verification

The design was verified through simulation and hardware debugging.

### Verification Results

- Standalone TinyML accelerator testbench: 10 original test vectors passed.
- RISC-V processor and accelerator integration simulation: passed.
- Hardware inference completion and status behavior: verified using ILA.
- Four additional hardware test vectors compared against an independent Python reference model.
- All 16 output comparisons across the four hardware vectors matched the reference results.

### Example Test Results

| Input Vector | Hidden Layer Output | Output Scores | Predicted Class |
|---|---|---|---|
| [0,1,2,3,4,5,6,7] | [207,188,121,213] | [-63,-42,-124] | 1 |
| [1,2,3,4,5,6,7,8] | [209,187,123,213] | [-65,-42,-120] | 1 |
| [10,20,30,40,50,60,70,80] | [258,182,152,210] | [-100,-71,-52] | 2 |
| [-1,-2,-3,-4,-5,-6,-7,-8] | [199,189,117,213] | [-57,-38,-135] | 1 |

These results validate the agreement between the hardware implementation and the independent reference model. They do not establish application-level neural network accuracy.

## 9. FPGA Implementation Results

The following results were obtained from the ILA-enabled routed implementation.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 3,986 | 53,200 | 7.49% |
| Slice Registers | 4,893 | 106,400 | 4.60% |
| BRAM Tiles | 6 | 140 | 4.29% |
| DSPs | 10 | 220 | 4.55% |
| Slices | 2,052 | 13,300 | 15.43% |

### Timing Analysis

| Parameter | Result |
|---|---:|
| Clock Frequency | 125 MHz |
| Clock Period | 8 ns |
| Worst Negative Slack (WNS) | +0.431 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.047 ns |
| Total Hold Slack (THS) | 0 ns |

The implementation met the specified 125 MHz timing constraint.

## 10. Repository Structure

```text
RV-TMAC/
│
├── README.md
├── LICENSE
│
├── docs/
│   ├── 01_introduction.md
│   ├── 02_system_architecture.md
│   ├── 03_riscv_processor.md
│   ├── 04_tinyml_accelerator.md
│   ├── 05_pipelined_mac.md
│   ├── 06_mmio_interface.md
│   ├── 07_neural_network.md
│   ├── 08_fixed_point_arithmetic.md
│   ├── 09_verification.md
│   ├── 10_fpga_implementation.md
│   ├── 11_performance_analysis.md
│   └── 12_future_work.md
│
├── rtl/
│   ├── cpu/
│   ├── accelerator/
│   ├── peripherals/
│   └── top/
│
├── simulation/
│   ├── testbenches/
│   ├── test_vectors/
│   └── reference_model/
│
├── constraints/
│
├── weights/
│
├── software/
│   ├── instruction_rom/
│   └── reference_model/
│
├── implementation/
│   ├── utilization/
│   ├── timing/
│   └── reports/
│
├── images/
│   ├── architecture/
│   ├── simulation/
│   ├── hardware/
│   └── vivado/
│
└── scripts/
    ├── simulation/
    └── verification/
```

## 11. Future Improvements

Potential future developments include:

- Integration with the Zynq Processing System.
- Support for externally supplied neural network inputs.
- AXI-based processor-to-accelerator communication.
- Configurable neural network parameters.
- Support for additional low-precision neural network operations.
- Performance comparison against software-only inference.
- Exploration of more advanced TinyML architectures.

---

## Project Status

**Current Status: FPGA implementation and functional verification completed.**

RV-TMAC demonstrates the integration of a custom RISC-V processor with a hardware-accelerated TinyML inference engine on the PYNQ-Z2 FPGA platform.
