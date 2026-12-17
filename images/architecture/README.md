# RV-TMAC Architecture Diagrams

This directory contains four architectural diagrams illustrating the design and internal organization of **RV-TMAC — RISC-V Based TinyML Neural Network Inference and MAC Acceleration Engine**.

The diagrams cover the complete FPGA system, RISC-V processor, TinyML inference accelerator and four-lane pipelined MAC unit.

## 1. Complete System Architecture

Provides an overview of the complete RV-TMAC system implemented on the PYNQ-Z2 FPGA.

![Complete System Architecture](system_architecture.png)

**Files:** `system_architecture.png` | [SVG Version](system_architecture.svg)

## 2. RISC-V CPU Architecture

Illustrates the internal organization of the custom multicycle RISC-V processor, including its datapath, control logic and memory-mapped peripheral interfaces.

![RISC-V CPU Architecture](cpu_architecture.png)

**Files:** `cpu_architecture.png` | [SVG Version](cpu_architecture.svg)

## 3. TinyML Inference Accelerator Architecture

Shows the hardware architecture of the 8-4-3 multilayer perceptron (MLP) inference accelerator, including its weight and bias memories, MAC datapath, activation and output processing.

![TinyML Accelerator Architecture](tinyml_accelerator.png)

**Files:** `tinyml_accelerator.png` | [SVG Version](tinyml_accelerator.svg)

## 4. Four-Lane Pipelined MAC Architecture

Illustrates the four-lane signed Multiply-Accumulate datapath, including parallel multipliers, pipeline registers, addition stages and result generation.

![Four-Lane MAC Pipeline](mac_pipeline.png)

**Files:** `mac_pipeline.png` | [SVG Version](mac_pipeline.svg)

## Architecture Summary

| Diagram | Description |
|---|---|
| System Architecture | Complete RV-TMAC hardware system |
| CPU Architecture | Custom multicycle RISC-V processor |
| TinyML Accelerator | Neural network inference architecture |
| MAC Pipeline | Four-lane pipelined arithmetic unit |

## File Formats

Each diagram is available in two formats:

- **PNG:** Embedded directly in this README for convenient viewing.
- **SVG:** Scalable vector version for high-resolution viewing.

These diagrams collectively illustrate the hardware architecture and internal datapaths of the RV-TMAC FPGA implementation.
