# 3. RISC-V Processor Architecture

## 3.1 Overview

The RV-TMAC processor subsystem is a custom multicycle RISC-V processor implemented using Verilog HDL.

It serves as the central control unit of the RV-TMAC architecture, responsible for instruction execution, arithmetic and logical operations, register management and communication with memory-mapped hardware peripherals.

The processor coordinates the execution of neural network inference by transferring input features to the TinyML accelerator, initiating computation and retrieving the resulting classification scores.

Unlike a conventional pipelined processor, the implemented processor uses a finite state machine (FSM) to divide instruction execution into multiple sequential stages.

## 3.2 Processor Architecture

The processor consists of the following major components:

- Instruction ROM
- Instruction Decoder
- Register File
- Arithmetic Logic Unit (ALU)
- Control Unit
- MAC MMIO Peripheral
- TinyML MMIO Peripheral

The processor's hardware hierarchy is organized as follows:

```text
              riscv_cpu
                  |
       +----------+----------+
       |          |          |
       v          v          v
 Instruction  Instruction  Register
    ROM        Decoder       File
                              |
                              v
                             ALU
                              |
                 +------------+------------+
                 |                         |
                 v                         v
             MAC MMIO                  TinyML MMIO
                 |                         |
                 v                         v
           Pipelined MAC             TinyML Accelerator
```

## 3.3 Multicycle Processor Architecture

The processor implements instruction execution using five sequential FSM states.

These states divide instruction processing into separate operations.

### 3.3.1 Fetch State

The Fetch state retrieves the instruction from the instruction ROM using the current program counter (PC).

The fetched instruction is made available to the instruction decoder.

The processor then proceeds to the Decode state.

### 3.3.2 Decode State

The Decode state interprets the fetched instruction.

The instruction decoder identifies the operation and extracts the relevant instruction fields, including:

- Opcode
- Source register indices
- Destination register index
- Immediate value
- Function fields

The required source register values are obtained from the register file.

The processor then proceeds to the Execute state.

### 3.3.3 Execute State

The Execute state performs the operation specified by the decoded instruction.

Depending on the instruction, the processor may perform:

- Arithmetic operations.
- Logical operations.
- Address calculations.
- Branch comparisons.
- Jump operations.

The ALU performs the required arithmetic and logical computations.

### 3.3.4 Memory State

The Memory state handles memory-related operations.

For load and store instructions, the processor performs the required memory or memory-mapped peripheral access.

In RV-TMAC, this state is particularly important because the processor uses load and store instructions to communicate with the TinyML accelerator.

### 3.3.5 Writeback State

The Writeback state completes instructions that produce a destination register result.

The calculated result is written into the register file when the instruction requires register writeback.

After completing the operation, the processor returns to the Fetch state to execute the next instruction.

## 3.4 Register File

The register file stores the general-purpose registers used by the processor.

It provides the source operands required for instruction execution and receives results from operations that write to destination registers.

The processor uses the register file to manage:

- Arithmetic operands.
- Memory addresses.
- Intermediate computation results.
- Accelerator control and output values.

The implemented instruction sequence uses registers to transfer neural network input features and retrieve inference results.

## 3.5 Arithmetic Logic Unit

The Arithmetic Logic Unit performs the arithmetic and logical operations required by the processor.

It supports the execution of operations such as:

- Addition.
- Subtraction.
- Bitwise logical operations.
- Comparisons.
- Address calculations.

The ALU is used during instruction execution and supports the processor's control and data-processing operations.

## 3.6 Instruction ROM

The processor obtains its instructions from an internal instruction ROM.

The ROM contains the program executed by the processor during operation.

In the current implementation, the instruction sequence performs the following tasks:

1. Loads the neural network input features.
2. Writes the features into the accelerator input registers.
3. Initiates neural network inference.
4. Polls the accelerator status register.
5. Reads the predicted class.
6. Retrieves the three output scores.
7. Enters a terminal execution loop.

The instruction ROM therefore contains the control program responsible for demonstrating processor-to-accelerator interaction.

## 3.7 Processor-to-Accelerator Communication

The processor communicates with the TinyML accelerator through a memory-mapped I/O interface.

The accelerator is accessed using load and store instructions.

The processor first writes eight input features to the corresponding MMIO addresses.

It then writes to the inference start register.

After initiating computation, the processor repeatedly reads the status register until the accelerator reports completion.

Once inference is complete, the processor retrieves the classification results.

This mechanism allows the processor to control a dedicated hardware accelerator using its normal instruction execution flow.

## 3.8 Instruction Execution Sequence

The processor's instruction sequence follows this general pattern:

```text
          Instruction Fetch
                 |
                 v
          Instruction Decode
                 |
                 v
            Execute
                 |
                 v
             Memory
                 |
                 v
            Writeback
                 |
                 v
          Next Instruction
```

The actual execution path depends on the instruction type.

For example, a store instruction transfers data to an MMIO peripheral, while a load instruction retrieves data from an accelerator register.

## 3.9 Role in Neural Network Inference

The RISC-V processor does not perform the complete neural network computation itself.

Instead, it coordinates the accelerator.

Its responsibilities include:

- Providing input features.
- Initiating accelerator execution.
- Monitoring computation status.
- Retrieving the predicted class.
- Reading the output scores.

The computationally intensive neural network operations are delegated to the TinyML accelerator and its pipelined MAC units.

This separation of control and computation is a key feature of the RV-TMAC architecture.

## 3.10 Summary

The custom multicycle RISC-V processor forms the control subsystem of RV-TMAC.

Its FSM-based instruction execution architecture provides sequential instruction processing, while the register file and ALU support general-purpose computation.

Through the memory-mapped I/O interface, the processor coordinates the TinyML accelerator and retrieves its inference results.

The integration of a programmable processor with specialized hardware acceleration demonstrates a processor-controlled approach to FPGA-based TinyML inference.
