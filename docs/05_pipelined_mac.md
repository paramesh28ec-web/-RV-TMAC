# 5. Pipelined MAC Architecture

## 5.1 Overview

The Multiply-Accumulate (MAC) unit is a fundamental computational component of the RV-TMAC architecture.

Neural network inference involves repeated multiplication and accumulation operations to calculate weighted sums across input features and neurons.

To accelerate these computations, RV-TMAC incorporates a four-lane pipelined MAC architecture.

The MAC engine is instantiated within the TinyML accelerator and performs the arithmetic operations required by the hidden and output layers.

## 5.2 MAC Operation

A Multiply-Accumulate operation performs multiplication followed by accumulation.

Its mathematical representation is:

$$
ACC_{next} = ACC_{current} + (A \times B)
$$

Where:

- $A$ represents the first operand.
- $B$ represents the second operand.
- $ACC$ represents the accumulated result.

In neural network inference, the operands correspond to input activations and their associated weights.

## 5.3 Four-Lane MAC Architecture

The RV-TMAC design uses four parallel MAC lanes.

These lanes allow multiple multiplication operations to be processed concurrently.

For the hidden layer, each neuron requires eight input-weight multiplications.

The eight input features are divided into two groups:

- Group 1: Features 0–3.
- Group 2: Features 4–7.

The partial results are combined to obtain the complete weighted sum.

```text
              INPUT FEATURES
                    |
          +---------+---------+
          |                   |
          v                   v
      Features 0–3        Features 4–7
          |                   |
          v                   v
      MAC Group 1         MAC Group 2
       (4 lanes)           (4 lanes)
          |                   |
          v                   v
      Partial Sum 1       Partial Sum 2
          |                   |
          +---------+---------+
                    |
                    v
              Sum Combination
                    |
                    v
               Bias Addition
                    |
                    v
           Fixed-Point Processing
                    |
                    v
             Neuron Activation
```

## 5.4 Hidden-Layer MAC Computation

Each hidden neuron receives eight input features.

For hidden neuron $j$, the weighted sum is:

$$
S_j = \sum_{i=0}^{7} X_i W^{(1)}_{j,i}
$$

Where:

- $X_i$ represents input feature $i$.
- $W^{(1)}_{j,i}$ represents the weight connecting input $i$ to hidden neuron $j$.
- $S_j$ represents the weighted sum before bias addition.

The computation is divided into two partial sums.

**First group — Features 0 to 3:**

$$
S_{j,0} = \sum_{i=0}^{3} X_i W^{(1)}_{j,i}
$$

**Second group — Features 4 to 7:**

$$
S_{j,1} = \sum_{i=4}^{7} X_i W^{(1)}_{j,i}
$$

The two partial sums are combined:

$$
S_j = S_{j,0} + S_{j,1}
$$

The corresponding bias is then added:

$$
A_j = S_j + 256B^{(1)}_j
$$

Where $B^{(1)}_j$ is the bias associated with hidden neuron $j$.

The accumulated result undergoes fixed-point rounding and saturation, followed by ReLU activation.

## 5.5 Hidden-Layer Activation

The ReLU activation function is applied to the hidden-layer result.

Its mathematical representation is:

$$
H_j = \max(0, R(A_j))
$$

Where:

- $A_j$ is the accumulated value before fixed-point processing.
- $R(A_j)$ represents the rounded and saturated result.
- $H_j$ represents the final hidden-layer activation.

This operation replaces negative values with zero while retaining non-negative values.

## 5.6 Output-Layer MAC Computation

The output layer consists of three neurons.

Each output neuron receives the four hidden-layer activations.

For output neuron $k$, the weighted sum is:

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

The three resulting values are the output scores of the neural network.

## 5.7 Pipeline Architecture

The MAC engine uses a pipelined implementation to organize arithmetic computation across multiple processing stages.

Pipelining allows different operations to occupy different stages of the hardware datapath, improving the potential throughput of the arithmetic unit.

The implementation uses a four-lane MAC datapath.

The exact pipeline stage boundaries, latency, initiation interval and internal register placement must be established from the final RTL implementation.

## 5.8 MAC Hardware Reuse

The MAC architecture is reused across the hidden and output layers.

Instead of implementing a completely separate arithmetic engine for every neuron, the accelerator uses its MAC hardware to perform the required computations.

This reduces the need for duplicated arithmetic resources.

The accelerator's control logic determines which weights and activations are supplied to the MAC engine during each computation.

## 5.9 Role in RV-TMAC

The pipelined MAC engine is responsible for the weighted accumulation operations required by the neural network.

Its integration with the TinyML accelerator provides dedicated arithmetic hardware, while the RISC-V processor handles instruction execution and accelerator control.

The resulting architecture separates general-purpose control from specialized neural network computation.

## 5.10 Summary

The RV-TMAC MAC subsystem implements a four-lane pipelined arithmetic architecture for accelerating neural network inference.

The hidden-layer computations are divided into two groups of four input features, with their partial sums combined to produce the neuron
