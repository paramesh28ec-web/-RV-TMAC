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

The mathematical operation for hidden neuron \(j\) is:

\[
H_j = \sum_{i=0}^{7} X_i W^{(1)}_{j,i} + B^{(1)}_j \times 256
\]

Where:

- \(X_i\) represents an input feature.
- \(W^{(1)}_{j,i}\) represents the corresponding hidden-layer weight.
- \(B^{(1)}_j\) represents the hidden-layer bias.
- \(H_j\) represents the accumulated result before fixed-point processing.

### Parallel MAC Computation

The eight input features are divided into two groups of four.

For each hidden neuron:

- MAC lane group 1 processes features 0–3.
- MAC lane group 2 processes features 4–7.

The partial accumulation results are combined with the corresponding bias.

```text
       Features 0–3          Features 4–7
            |                     |
            v                     v
         MAC 0                 MAC 1
            |                     |
            v                     v
       Partial Sum 0         Partial Sum 1
            |                     |
            +----------+----------+
                       |
                       v
                 Sum Combination
                       |
                       v
                  Bias Addition
                       |
                       v
               Fixed-Point Rounding
                       |
                       v
                  ReLU Activation
                       |
                       v
               Hidden-Layer Output
```

This computation is repeated for all four hidden neurons.

## 4.6 Fixed-Point Processing

The accelerator uses fixed-point arithmetic to perform neural network inference using integer-based hardware operations.

After accumulation and bias addition, the result undergoes fixed-point rounding.

The implementation uses signed round-to-nearest, ties-to-even rounding.

This is followed by saturation to prevent positive overflow beyond the supported 16-bit output range.

The resulting hidden-layer value is passed to the activation function.

The detailed arithmetic implementation is documented in `08_fixed_point_arithmetic.md`.

## 4.7 ReLU Activation

The hidden layer uses the Rectified Linear Unit (ReLU) activation function.

The mathematical operation is:

\[
ReLU(x) = \max(0,x)
\]

Negative values are replaced with zero, while positive values are retained.

This introduces non-linearity into the neural network and produces the hidden activations required by the output layer.

## 4.8 Output-Layer Computation

The output layer consists of three neurons.

Each output neuron receives the four hidden-layer activations.

The weighted accumulation for output neuron \(k\) is:

\[
O_k = \sum_{j=0}^{3} H_j W^{(2)}_{k,j} + B^{(2)}_k \times 256
\]

Where:

- \(H_j\) represents a hidden-layer activation.
- \(W^{(2)}_{k,j}\) represents an output-layer weight.
- \(B^{(2)}_k\) represents the output-layer bias.
- \(O_k\) represents the output accumulation before fixed-point processing.

The output computations use the pipelined MAC architecture.

The resulting values are processed using fixed-point rounding and saturation.

## 4.9 Output Scores and Classification

The accelerator produces three output scores corresponding to the three output neurons.

An argmax operation identifies the index of the neuron with the highest output score.

The classification operation is:

\[
Class = \operatorname{argmax}(O_0,O_1,O_2)
\]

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

After completion, the processor retrieves the predicted class and output scores from the
