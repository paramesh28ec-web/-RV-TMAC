# 10. FPGA Implementation

## 10.1 Introduction

RV-TMAC was implemented on the PYNQ-Z2 FPGA development board using the AMD Vivado Design Suite.

The design integrates a custom RISC-V processor, a TinyML accelerator and pipelined MAC hardware entirely within the FPGA Programmable Logic (PL).

The implementation demonstrates how a processor and a dedicated neural network accelerator can operate together on a single FPGA device.

## 10.2 Hardware Platform

The hardware platform used for implementation is:

| Component | Specification |
|---|---|
| FPGA Board | PYNQ-Z2 |
| FPGA Device | Xilinx Zynq-7000 |
| FPGA Part | XC7Z020-1CLG400 |
| Development Tool | AMD Vivado 2024.1 |
| Hardware Description Language | Verilog HDL |
| Main Clock Frequency | 125 MHz |
| Clock Period | 8 ns |

## 10.3 FPGA Architecture

The RV-TMAC architecture is implemented entirely within the FPGA Programmable Logic.

The main hardware components include:

- Custom RISC-V processor.
- Instruction ROM.
- Instruction decoder.
- Register file.
- Arithmetic Logic Unit (ALU).
- MAC MMIO peripheral.
- TinyML MMIO interface.
- TinyML accelerator.
- Pipelined MAC units.

The ARM processing system is not used to execute the inference program in the current implementation.

## 10.4 RTL Module Hierarchy

The top-level module is `riscv_tinyml_fpga_top`.

The major module hierarchy is:

```text
riscv_tinyml_fpga_top
    |
    └── riscv_cpu
          |
          ├── instruction_rom
          |
          ├── instruction_decoder
          |
          ├── register_file
          |
          ├── alu
          |
          ├── mac_mmio
          |      |
          |      └── mac_pipelined
          |
          └── tinyml_mmio
                 |
                 └── tinyml_accelerator
                        |
                        └── mac_pipelined
```

The top-level module connects the processor to the external clock, reset and LED interfaces.

## 10.5 Clock and Reset Configuration

The design operates using a 125 MHz clock.

The corresponding clock period is:

$$
T = \frac{1}{f}
$$

$$
T = \frac{1}{125 \times 10^6}
$$

$$
T = 8\ ns
$$

The reset signal is controlled through the board's push-button interface.

BTN0 is used as the active reset input.

The top-level design also exposes LED outputs for basic system monitoring.

## 10.6 Top-Level LED Indicators

The top-level module provides LED indicators to observe the system's operating state.

| Indicator | Function |
|---|---|
| LED 0 | Heartbeat |
| LED 1 | CPU activity |
| LED 2 | Inference completion |
| LED 3 | State indication |

These indicators provide a simple way to observe system activity during FPGA operation.

## 10.7 FPGA Implementation Flow

The FPGA implementation follows the standard Vivado design flow.

The major stages are:

1. RTL source integration.
2. Top-level module configuration.
3. XDC constraint assignment.
4. RTL elaboration and synthesis.
5. Design optimization.
6. Placement.
7. Routing.
8. Timing analysis.
9. Bitstream generation.
10. FPGA programming.

The generated bitstream is programmed onto the PYNQ-Z2 board for hardware execution.

## 10.8 Hardware Programming and Execution

After successful bitstream generation, the FPGA is programmed with the RV-TMAC hardware design.

The processor executes its instruction sequence from the internal instruction ROM.

The inference process is performed as follows:

1. The processor loads the input features.
2. The processor starts the TinyML accelerator through MMIO.
3. The accelerator performs neural network inference.
4. The processor monitors the completion status.
5. The processor retrieves the predicted class and output scores.

The hardware execution can be monitored using the board LEDs and internal ILA signals.

## 10.9 Implementation Summary

RV-TMAC demonstrates the implementation of a custom RISC-V processor and TinyML accelerator on the PYNQ-Z2 FPGA platform.

The design uses a 125 MHz clock and integrates its processor, control logic and neural network computation hardware within the Programmable Logic.

The successful bitstream generation and hardware verification demonstrate the feasibility of the proposed FPGA-based TinyML acceleration architecture.

## 10.10 Conclusion

The FPGA implementation provides the hardware foundation for RV-TMAC.

By integrating the RISC-V processor and pipelined MAC-based TinyML accelerator within the FPGA, the design demonstrates a standalone hardware platform for neural network inference.

The implementation results provide the basis for evaluating FPGA resource utilization and timing performance.
