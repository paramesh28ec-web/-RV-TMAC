# 4. TinyML Neural Network Accelerator

## 4.1 Overview

The TinyML accelerator is a dedicated hardware subsystem designed to perform neural network inference within the RV-TMAC architecture.

It is integrated with the custom RISC-V processor through a memory-mapped I/O interface.

The accelerator performs the computationally intensive operations of a feed-forward neural network using dedicated arithmetic hardware rather than requiring the processor to execute every multiplication and accumulation through software instructions.

The implemented neural network follows an 8-4-3 architecture, consisting of eight input features, four hidden-layer neurons and three output neurons.

## 4.2 Neural Network Architecture

The accelerator implements a fully connected feed-forward neural network with the following structure:

```text
       INPUT LAYER       HIDDEN LAYER       OUTPUT LAYER

       Feature 0  ─┐
       Feature 1   │
       Feature 2   │
       Feature 3   ├──>  4 Neurons  ───>  3 Outputs
       Feature 4   │
       Feature 5   │
       Feature 6   │
       Feature 7  ─┘

          8                4                  3
```

The network consists of two computational layers:

- Hidden layer: 8 inputs connected to 4 neurons.
- Output layer: 4 hidden activations connected to 3 output neurons.

Each neuron performs weighted accumulation followed by bias addition.

## 4.3 Accelerator Architecture

The TinyML accelerator consists of the following functional operations:

1. Input feature handling.
2. Hidden-layer computation.
3. Bias addition and fixed-point processing.
4. ReLU activation.
5. Output-layer computation.
6. Output score generation.
7. Argmax classification.

The accelerator uses pipelined MAC hardware to perform the multiply-accumulate operations required by both neural network layers.

## 4.4 Input Feature Processing

The network accepts eight input features.

Each feature is represented using a signed 16-bit fixed-point value and is accessed through a separate 32-bit MMIO register.

The processor writes the input features into the accelerator before initiating inference.

The accelerator uses these values during hidden-layer computation.

## 4.5 Hidden-Layer Computation

The hidden layer contains four neurons.

Each neuron receives all eight input features and performs a weighted sum.

For hidden neuron $j$, the weighted accumulation is:

$$
S_j = \sum_{i=0}^{7} X_i W^{(1)}_{j,i}
$$

Where:

- $X_i$ represents input feature $i$.
- $W^{(1)}_{j,i}$ represents the weight connecting input $i$ to hidden neuron $j$.
- $S_j$ represents the weighted sum before bias addition.

The corresponding bias is added:

$$
A_j = S_j + 256B^{(1)}_j
$$

Where $B^{(1)}_j$ represents the bias associated with hidden neuron $j$.

The accumulated result is passed through fixed-point rounding and saturation.

## 4.6 Fixed-Point Processing

The accelerator uses fixed-point arithmetic to perform neural network inference using integer-based hardware operations.

After accumulation and bias addition, the result undergoes signed round-to-nearest, ties-to-even processing.

The rounded result is then saturated to the supported positive 16-bit output range.

The resulting hidden-layer value is passed to the activation function.

The detailed arithmetic implementation is documented in `08_fixed_point_arithmetic.md`.

## 4.7 ReLU Activation

The hidden layer uses the Rectified Linear Unit (ReLU) activation function.

Its mathematical representation is:

$$
ReLU(x) = \max(0,x)
$$

The final hidden-layer activation can be represented as:

$$
H_j = \max(0,R(A_j))
$$

Where:

- $A_j$ represents the accumulated value before fixed-point processing.
- $R(A_j)$ represents the rounded and saturated result.
- $H_j$ represents the final hidden-layer activation.

Negative values are replaced with zero, while non-negative values are retained.

## 4.8 Output-Layer Computation

The output layer consists of three neurons.

Each output neuron receives the four hidden-layer activations.

For output neuron $k$, the weighted accumulation is:

$$
S^{(2)}_k = \sum_{j=0}^{3} H_j W^{(2)}_{k,j}
$$

Where:

- $H_j$ represents hidden-layer activation $j$.
- $W^{(2)}_{k,j}$ represents the weight connecting hidden neuron $j$ to output neuron $k$.
- $S^{(2)}_k$ represents the output-layer weighted sum.

The corresponding bias is added:

$$
A^{(2)}_k = S^{(2)}_k + 256B^{(2)}_k
$$

Where $B^{(2)}_k$ represents the bias of output neuron $k$.

The output is then processed using fixed-point rounding and saturation:

$$
O_k = R(A^{(2)}_k)
$$

The three resulting values represent the output scores of the neural network.

## 4.9 Output Scores and Classification

The accelerator produces three output scores corresponding to the three output neurons.

An argmax operation identifies the index of the neuron with the highest output score.

The classification operation is:

$$
Class = \operatorname{argmax}_{k \in \{0,1,2\}}(O_k)
$$

The accelerator provides the following results:

- Predicted class.
- Output score 0.
- Output score 1.
- Output score 2.

The scores are raw fixed-point network outputs and should not be interpreted as calibrated probabilities.

## 4.10 Accelerator Control and Status

The TinyML accelerator is controlled through its memory-mapped register interface.

The processor uses the control register to initiate inference.

The accelerator performs the neural network computation and updates its completion status.

The processor polls the status register to determine when inference has completed.

After completion, the processor retrieves the predicted class and output scores from the corresponding result registers.

## 4.11 Weight and Bias Storage

The neural network uses predefined weight and bias parameters stored in memory initialization files.

The parameter sets correspond to the two fully connected layers:

- Input-to-hidden weights and biases.
- Hidden-to-output weights and biases.

The current implementation uses demonstration parameters for functional verification of the accelerator.

Application-specific model accuracy has not been established.

## 4.12 Summary

The TinyML accelerator performs neural network inference using dedicated fixed-point arithmetic hardware.

Its 8-4-3 architecture processes eight input features through four hidden neurons and generates three output scores.

The pipelined MAC engine accelerates the weighted accumulation operations, while fixed-point rounding, saturation and ReLU activation support the neural network computation.

The final output is determined using an argmax classification operation.

The accelerator demonstrates the integration of a compact neural network inference engine with a custom RISC-V processor on an FPGA.
