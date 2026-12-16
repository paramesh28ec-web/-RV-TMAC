# Simulation Test Vectors

This directory contains the input test vectors and expected outputs used to verify the RV-TMAC TinyML accelerator.

## Files

### 1. `test_vectors.mem`
Contains the input feature values used for neural network inference.

- 10 test cases.
- 8 input features per test case.
- Signed 16-bit feature values represented in hexadecimal format.
- 80 feature values in total.

### 2. `expected_classes.mem`
Contains the expected predicted class for each test case.

- 10 expected classification results.
- One class value per test case.

### 3. `expected_scores.txt`
Contains the expected output scores generated for each test case.

- 10 test cases.
- 3 output scores per test case.
- Scores correspond to the three output neurons.

## Neural Network Configuration

The test vectors correspond to the RV-TMAC 8-4-3 Multilayer Perceptron (MLP) architecture.

- Input layer: 8 features
- Hidden layer: 4 neurons
- Output layer: 3 neurons

## Purpose

These files are loaded by the standalone TinyML accelerator testbench to compare hardware-generated inference results against expected outputs.

They help verify the correctness of neural network computation, fixed-point arithmetic and predicted class generation.

## Verification

The standalone accelerator testbench uses these files to perform 10 test cases and report pass/fail results.

The test data must remain consistent with the corresponding testbench and reference calculations.
