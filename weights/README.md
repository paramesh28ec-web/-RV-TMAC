# Neural Network Weights and Biases

This directory contains the weight and bias initialization files used by the RV-TMAC TinyML accelerator.

## Neural Network Architecture

The accelerator implements an 8-4-3 Multilayer Perceptron (MLP).

- Input layer: 8 features
- Hidden layer: 4 neurons
- Output layer: 3 neurons

## Parameter Files

| File | Description | Number of Values |
|---|---|---:|
| `W1.mem` | Weights connecting the input layer to the hidden layer | 32 |
| `b1.mem` | Bias values for the hidden layer | 4 |
| `W2.mem` | Weights connecting the hidden layer to the output layer | 12 |
| `b2.mem` | Bias values for the output layer | 3 |

## Parameter Organization

- `W1.mem` stores the first-layer weights used to calculate hidden-neuron activations.
- `b1.mem` stores the corresponding hidden-layer biases.
- `W2.mem` stores the second-layer weights used to calculate output scores.
- `b2.mem` stores the corresponding output-layer biases.

## Storage Format

The parameters are stored in hexadecimal memory initialization (`.mem`) files.

These values are used by the hardware accelerator during neural network inference.

## Purpose

The weight and bias files configure the neural network computations performed by the TinyML accelerator. They are essential for producing the hidden-layer activations and final output scores.
