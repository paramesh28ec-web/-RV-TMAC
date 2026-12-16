
# 1. Introduction

## 1.1 Background

Machine learning applications increasingly require efficient computational architectures capable of performing inference with low latency and limited hardware resources.

A significant portion of neural network computation consists of Multiply-Accumulate (MAC) operations. Executing these operations entirely through a general-purpose processor can introduce computational overhead, particularly when processing multiple input features and neural network layers.

Hardware acceleration provides an alternative by implementing computationally intensive operations using dedicated digital logic.

RV-TMAC explores this approach through the integration of a custom RISC-V processor, a TinyML neural network accelerator and a pipelined MAC architecture on an FPGA platform.

## 1.2 Project Motivation

The project aims to investigate how a custom processor can coordinate with specialized hardware to accelerate neural network inference.

Rather than relying entirely on software execution, the architecture assigns neural network computations to a dedicated accelerator while retaining processor-based instruction execution and control.

This provides an opportunity to explore:

- Custom processor design using RISC-V.
- Hardware/software interaction through memory-mapped I/O.
- Parallel multiply-accumulate computation.
- Fixed-point neural network inference.
- FPGA-based hardware implementation and verification.

## 1.3 Project Objectives

The primary objectives of RV-TMAC are:

1. Design and implement a custom multicycle RISC-V processor using Verilog HDL.
2. Develop a hardware-accelerated TinyML neural network inference engine.
3. Implement a four-lane pipelined MAC architecture for neural network computations.
4. Establish processor-to-accelerator communication using a memory-mapped register interface.
5. Implement fixed-point arithmetic with rounding, activation and saturation.
6. Integrate the processor and accelerator into a unified FPGA architecture.
7. Verify functional correctness through simulation and hardware testing.
8. Evaluate FPGA resource utilization and timing performance.

## 1.4 Proposed Architecture

RV-TMAC consists of three major computational components:

- **RISC-V Processor:** Executes instructions, manages system operations and controls accelerator execution.
- **TinyML Accelerator:** Performs neural network inference using dedicated hardware.
- **Pipelined MAC Engine:** Accelerates the multiply-accumulate operations required by the neural network.

The processor communicates with the accelerator through a memory-mapped I/O interface.

## 1.5 Implementation Platform

The design is implemented using Verilog HDL and deployed on the PYNQ-Z2 development board, based on the AMD/Xilinx Zynq-7000 XC7Z020 FPGA.

The design operates at a target clock frequency of 125 MHz and was developed using AMD Vivado 2024.1.

## 1.6 Project Scope

The current implementation focuses on a compact feed-forward neural network with:

- 8 input features.
- 4 hidden-layer neurons.
- 3 output neurons.
- Four parallel MAC lanes.
- Fixed-point arithmetic.
- ReLU activation.
- Argmax-based classification.

The current demonstration weights are used to validate the hardware architecture and functional correctness.

The project does not claim application-specific machine learning accuracy or demonstrate a trained production model.

## 1.7 Project Outcome

The completed implementation demonstrates the integration of a custom RISC-V processor and a hardware-accelerated TinyML inference engine on an FPGA.

Functional verification was performed through simulation, comparison with an independent Python reference model and hardware debugging using the Integrated Logic Analyzer (ILA).

The implementation also underwent FPGA synthesis, placement, routing and timing analysis to evaluate its hardware resource requirements and operating performance.
