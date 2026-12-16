# RISC-V CPU

This directory contains the RTL source files for the custom RISC-V processor used in the RV-TMAC project.

## Modules

- `riscv_cpu.v` – Main processor module.
- `instruction_rom.v` – Stores the processor instructions.
- `instruction_decoder.v` – Decodes supported RISC-V instructions.
- `register_file.v` – Implements the processor register file.
- `alu.v` – Performs arithmetic and logical operations.

## Function

The processor executes instructions using a multicycle control architecture with FETCH, DECODE, EXECUTE, MEMORY and WRITEBACK stages.

The CPU communicates with the TinyML accelerator through a memory-mapped interface.
