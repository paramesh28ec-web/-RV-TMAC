# FPGA Top-Level Module

This directory contains the top-level RTL module for the RV-TMAC FPGA implementation.

## Module

- `riscv_tinyml_fpga_top.v` – Top-level module connecting the RISC-V processor and TinyML acceleration system.

## Function

The top-level module provides the FPGA interface and connects the processor subsystem to the accelerator architecture.

It handles the external clock, reset and LED output signals.

## Target Platform

- FPGA Board: PYNQ-Z2
- FPGA Device: Xilinx Zynq-7000 (XC7Z020)
- Development Tool: Vivado 2024.1
