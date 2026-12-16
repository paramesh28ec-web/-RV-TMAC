# 8. Fixed-Point Arithmetic

## 8.1 Introduction

RV-TMAC uses fixed-point arithmetic inside its TinyML accelerator to perform neural network inference using hardware-efficient integer operations.

Fixed-point arithmetic represents fractional values using integers with an implied scaling factor. This avoids the need for floating-point arithmetic units and makes the accelerator suitable for resource-constrained FPGA implementations.

The accelerator uses signed 16-bit values for input features and fixed-point weight and bias parameters.

## 8.2 Fixed-Point Representation

A fixed-point number represents a real value using an integer and a predefined scaling factor.

The relationship between the stored integer and its corresponding real value is:

$$
Real\ Value = \frac{Stored\ Value}{Scaling\ Factor}
$$

For the fixed-point operations used in RV-TMAC, the scaling factor is 256.

Therefore:

$$
Real\ Value = \frac{Stored\ Value}{256}
$$

This corresponds to an eight-bit fractional representation, commonly referred to as Q8 fractional scaling.

For example, consider a stored integer value of 512.

$$
Real\ Value = \frac{512}{256} = 2.0
$$

Similarly, a stored value of 128 represents:

$$
Real\ Value = \frac{128}{256} = 0.5
$$

## 8.3 Signed Number Representation

The accelerator uses signed 16-bit values for input features.

A signed 16-bit two's-complement integer can represent values in the range:

$$
-32768 \leq X \leq 32767
$$

Negative values are represented using two's-complement encoding.

This allows the accelerator to process both positive and negative input features and neural network parameters.

## 8.4 Multiply-Accumulate Operations

The pipelined MAC unit performs multiplication and accumulation operations required by the neural network.

For each operation, an input value is multiplied by its corresponding weight, and the products are accumulated.

The general MAC operation is:

$$
ACC = \sum_{i=0}^{N-1}(X_i \times W_i)
$$

Where:

- $X_i$ represents an input value.
- $W_i$ represents its corresponding weight.
- $ACC$ represents the accumulated result.
- $N$ represents the number of multiplication operations.

Since multiplication increases the number of bits required to represent a result, intermediate values must preserve sufficient precision to avoid overflow.

## 8.5 Bias Scaling

The neural network uses predefined bias values stored in fixed-point format.

The bias contribution is scaled before being added to the accumulated MAC result.

For the hidden layer, the bias contribution is represented as:

$$
Bias\ Contribution = B1_n \times 256
$$

The hidden-layer accumulated result becomes:

$$
H_n = MAC_0 + MAC_1 + (B1_n \times 256)
$$

Similarly, for the output layer:

$$
Y_o = MAC + (B2_o \times 256)
$$

This maintains consistency between the fixed-point representations of the accumulated products and the bias values.

## 8.6 Rounding

After accumulation, the accelerator converts the intermediate result back to the required fixed-point output representation.

The implementation uses round-to-nearest, ties-to-even rounding.

This rounding method selects the nearest integer. When a value lies exactly halfway between two integers, the result is rounded toward the nearest even integer.

This helps reduce systematic rounding bias over repeated calculations.

The exact bit-level implementation of the rounding logic will be documented after final RTL verification.

## 8.7 ReLU Activation and Saturation

After the hidden-layer computation, the ReLU activation function is applied.

$$
ReLU(x) = \max(0,x)
$$

Negative values are replaced with zero.

The accelerator also uses saturation to prevent positive results from exceeding the maximum representable signed 16-bit value.

The positive saturation limit is:

$$
Maximum\ Value = 32767
$$

The resulting value is constrained to the supported output range.

The exact ordering of rounding, ReLU activation and saturation will be confirmed during RTL verification.

## 8.8 Advantages of Fixed-Point Arithmetic

Fixed-point arithmetic provides several advantages for FPGA-based TinyML acceleration:

- Reduces the need for floating-point hardware.
- Supports efficient integer multiplication and accumulation.
- Reduces computational complexity.
- Enables predictable hardware implementation.
- Helps control FPGA resource utilization.
- Supports low-precision neural network inference.

These characteristics make fixed-point arithmetic suitable for embedded machine learning applications.

## 8.9 Summary

RV-TMAC uses fixed-point arithmetic to perform neural network computations efficiently in FPGA hardware.

The accelerator uses signed integer representations, scaled bias addition, multiply-accumulate operations, rounding, ReLU activation and saturation.

These operations allow the TinyML accelerator to perform neural network inference without relying on floating-point computation.

The exact arithmetic widths, rounding implementation and saturation behaviour will be cross-checked against the RTL during final verification.
