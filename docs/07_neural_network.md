# 7. Neural Network Architecture

## 7.1 Introduction

RV-TMAC integrates a hardware-accelerated feedforward neural network for TinyML inference.

The neural network is implemented as a Multi-Layer Perceptron (MLP) consisting of an input layer, a hidden layer and an output layer.

The network architecture is:

**8 Input Neurons → 4 Hidden Neurons → 3 Output Neurons**

The computation is performed by the TinyML accelerator, which uses the pipelined MAC unit to accelerate the multiply-accumulate operations.

## 7.2 Network Architecture

The neural network consists of three layers.

| Layer | Number of Neurons | Function |
|---|---:|---|
| Input Layer | 8 | Receives input features |
| Hidden Layer | 4 | Performs weighted computation and ReLU activation |
| Output Layer | 3 | Computes output scores for classification |

The network contains:

- 8 input features.
- 4 hidden neurons.
- 3 output neurons.
- 32 input-to-hidden weights.
- 12 hidden-to-output weights.
- 4 hidden-layer biases.
- 3 output-layer biases.

The total number of weights is:

$$
W_{total} = (8 \times 4) + (4 \times 3)
$$

$$
W_{total} = 44
$$

The total number of biases is:

$$
B_{total} = 4 + 3 = 7
$$

## 7.3 Input Layer

The input layer receives eight signed fixed-point feature values from the RISC-V processor through the MMIO interface.

These features are stored in the accelerator's input registers before inference begins.

The input vector is represented as:

$$
X = [x_0,x_1,x_2,x_3,x_4,x_5,x_6,x_7]
$$

Each feature is represented using a signed 16-bit value.

The input layer does not perform any weighted computation. It supplies the feature values to the hidden layer.

## 7.4 Hidden Layer

The hidden layer contains four neurons.

Each hidden neuron receives all eight input features and performs a weighted sum followed by bias addition.

The computation for hidden neuron $n$ is:

$$
H_n = \sum_{i=0}^{7}(W1_{n,i} \times X_i) + B1_n
$$

Where:

- $X_i$ represents an input feature.
- $W1_{n,i}$ represents the corresponding input-to-hidden weight.
- $B1_n$ represents the hidden-layer bias.
- $H_n$ represents the hidden neuron's accumulated result.

### 7.4.1 MAC-Based Computation

The accelerator uses a four-lane pipelined MAC unit.

Since each hidden neuron has eight input features, its computation is divided into two groups of four products.

The first MAC operation processes:

$$
MAC_0 = \sum_{i=0}^{3}(W1_{n,i} \times X_i)
$$

The second MAC operation processes:

$$
MAC_1 = \sum_{i=4}^{7}(W1_{n,i} \times X_i)
$$

The two partial sums are combined with the bias:

$$
H_n = MAC_0 + MAC_1 + (B1_n \times 256)
$$

This approach allows the four-lane MAC architecture to process the eight input features in two groups.

### 7.4.2 ReLU Activation

After the weighted sum and bias computation, the hidden-layer result passes through the Rectified Linear Unit (ReLU) activation function.

The ReLU function is:

$$
ReLU(x) = \max(0,x)
$$

It replaces negative values with zero while preserving positive values.

The activated hidden-layer outputs are then used as inputs to the output layer.

## 7.5 Output Layer

The output layer contains three neurons.

Each output neuron receives the four hidden-layer activations and performs a weighted sum followed by bias addition.

For output neuron $o$:

$$
Y_o = \sum_{i=0}^{3}(W2_{o,i} \times A_i) + B2_o
$$

Where:

- $A_i$ represents a hidden-layer activation.
- $W2_{o,i}$ represents the hidden-to-output weight.
- $B2_o$ represents the output-layer bias.
- $Y_o$ represents the output score before final classification.

The output layer uses the pipelined MAC unit to perform the required multiply-accumulate operations.

The three resulting scores correspond to the three output classes.




## 7.6 Classification Using Argmax

After the output layer generates three scores, the accelerator performs an **argmax operation**.

Argmax selects the index of the largest output score.

The predicted class is calculated as:

$$
\text{Predicted Class} = \underset{o \in \{0,1,2\}}{\operatorname{arg\,max}} \; Y_o
$$

Where:
- $Y_o$ represents the output score of neuron $o$.
- $o$ represents the output neuron index.
- The possible class indices are 0, 1 and 2.

For example, consider the following output scores:

$$
Y = [-63,\;-42,\;-124]
$$

The largest score is:

$$
\max(Y) = -42
$$

This score belongs to output neuron 1. Therefore:

$$
\boxed{\text{Predicted Class} = 1}
$$

The predicted class and all three output scores are made available through the accelerator's MMIO registers.


## 7.7 Weight and Bias Storage

The neural network uses predefined weights and biases stored in memory initialization files.

These files are loaded into the accelerator's internal memory during FPGA implementation.

The stored parameters include:

| Parameter | Quantity |
|---|---:|
| Input-to-hidden weights | 32 |
| Hidden-to-output weights | 12 |
| Hidden-layer biases | 4 |
| Output-layer biases | 3 |

The weight and bias values are represented using fixed-point arithmetic.

The current implementation uses predefined demonstration parameters. The model's application-specific training and accuracy are outside the scope of the current hardware verification.

## 7.8 Complete Inference Flow

The complete neural network inference process is:

```text
              INPUT FEATURES
                    |
                    v
             8 INPUT NEURONS
                    |
                    v
           WEIGHTED SUM + BIAS
                    |
                    v
            4 HIDDEN NEURONS
                    |
                    v
              ReLU ACTIVATION
                    |
                    v
           WEIGHTED SUM + BIAS
                    |
                    v
             3 OUTPUT NEURONS
                    |
                    v
             OUTPUT SCORES
                    |
                    v
              ARGMAX UNIT
                    |
                    v
             PREDICTED CLASS
```

The RISC-V processor initiates the inference operation and retrieves the results through the MMIO interface.

The computationally intensive neural network operations are performed inside the FPGA accelerator.

## 7.9 Summary

RV-TMAC implements an 8-4-3 feedforward neural network using a hardware accelerator.

The four-lane pipelined MAC unit accelerates the weighted-sum computations in both the hidden and output layers.

ReLU provides hidden-layer activation, while argmax determines the final predicted class.

By implementing these operations in FPGA hardware, RV-TMAC demonstrates the integration of a RISC-V processor with a dedicated TinyML inference accelerator.
