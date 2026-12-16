# Python Reference Model

This directory contains the software reference model used to independently calculate expected TinyML inference results.

## Purpose

The reference model provides a software-based implementation of the neural network computations performed by the RV-TMAC hardware accelerator.

## Neural Network

The reference model corresponds to the 8-4-3 MLP architecture:

- 8 input features
- 4 hidden neurons
- 3 output neurons

## Arithmetic

The model is intended to reproduce the hardware fixed-point computation, including:

- Multiply-Accumulate operations.
- Bias addition.
- Fixed-point rounding.
- ReLU activation.
- Output score calculation.
- Argmax-based class prediction.

## Verification

The calculated software outputs are compared against hardware-generated results to verify computational agreement.

Actual scripts and execution instructions will be documented alongside the uploaded source files.
