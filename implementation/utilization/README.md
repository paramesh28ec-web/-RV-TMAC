# FPGA Resource Utilization

This directory contains the FPGA resource utilization results for **RV-TMAC (RISC-V Based TinyML Neural Network Inference and MAC Acceleration Engine)**, implemented on the PYNQ-Z2 FPGA using AMD Vivado 2024.1.

## Target Device

| Parameter | Value |
|---|---|
| FPGA Board | PYNQ-Z2 |
| FPGA Device | XC7Z020-1CLG400 |
| Design Tool | Vivado 2024.1 |
| Clock Frequency | 125 MHz |

## Resource Utilization Summary

The following results were obtained from the implemented design.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| LUT | 3,987 | 53,200 | 7.49% |
| LUTRAM | 432 | 17,400 | 2.48% |
| Flip-Flops (FF) | 4,893 | 106,400 | 4.60% |
| BRAM | 6 | 140 | 4.29% |
| DSP | 10 | 220 | 4.55% |
| IO | 6 | 125 | 4.80% |

## Resource Analysis

- **LUT:** Used for combinational logic, control logic and arithmetic-related logic.
- **LUTRAM:** LUT resources configured to implement distributed memory.
- **Flip-Flops:** Used for sequential logic, registers, pipeline stages and state storage.
- **BRAM:** Used for on-chip block memory.
- **DSP:** Dedicated arithmetic resources used for hardware multiplication and related operations.
- **IO:** FPGA input/output resources used by the design.

## Summary

The design occupies a relatively small percentage of the available FPGA resources. LUT utilization is 7.49%, while DSP utilization is 4.55%.

This leaves considerable FPGA resources available for potential future enhancements and additional hardware acceleration features.

<img width="452" height="309" alt="image" src="https://github.com/user-attachments/assets/d11e9056-82d7-4ba9-af60-266b04dc90b0" />
