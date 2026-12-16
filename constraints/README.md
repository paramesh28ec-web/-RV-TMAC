# FPGA Constraints

This directory contains the Xilinx Design Constraints (XDC) file used for the RV-TMAC FPGA implementation.

## Files

### `riscv_tinyml_fpga_top.xdc`

Contains the implementation constraints for the FPGA top-level design.

## Constraints

The XDC file defines the FPGA-specific implementation requirements, which may include:

- Main clock definition (125 MHz).
- FPGA package pin assignments.
- Input and output pin constraints.
- Clock-related timing constraints.
- Electrical I/O standards.

## Target Platform

- FPGA Board: PYNQ-Z2
- FPGA Family: Xilinx Zynq-7000
- FPGA Device: XC7Z020-1CLG400
- Development Tool: Vivado 2024.1

## Purpose

These constraints guide Vivado during synthesis, placement and routing to ensure that the design is correctly mapped to the target FPGA hardware.

## Notes

The actual XDC file should be used without modifying its pin assignments or timing requirements unless the hardware configuration changes.
