# TinyML Accelerator

This directory contains the RTL source files for the hardware acceleration units used in RV-TMAC.

## Modules

- `tinyml_accelerator.v` – Implements the neural network inference accelerator.
- `mac_pipelined.v` – Implements the four-lane pipelined Multiply-Accumulate unit.

## Function

The accelerator performs an 8-4-3 multilayer perceptron (MLP) inference operation.

The pipelined MAC unit accelerates the multiply-accumulate operations required for neural network computation.

The design uses fixed-point arithmetic to support resource-efficient FPGA implementation.
