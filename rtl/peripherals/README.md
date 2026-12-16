# Memory-Mapped Peripherals

This directory contains the memory-mapped interface modules used by the RV-TMAC processor and accelerator.

## Modules

- `mac_mmio.v` – Provides memory-mapped access to the standalone MAC unit.
- `tinyml_mmio.v` – Provides memory-mapped communication with the TinyML accelerator.

## Function

These interfaces allow the RISC-V processor to access accelerator registers through memory-mapped addresses.

They support input data transfer, accelerator control, status monitoring and output retrieval.
