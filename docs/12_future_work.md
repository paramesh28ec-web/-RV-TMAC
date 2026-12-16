# 12. Future Work

## 12.1 Introduction

RV-TMAC demonstrates the integration of a custom RISC-V processor with a hardware-accelerated TinyML inference engine using FPGA technology.

Although the current implementation successfully demonstrates neural network inference, several improvements can be explored to extend its capabilities, improve performance and support more practical applications.

## 12.2 AXI-Based Processor and Accelerator Integration

The current design uses an internal MMIO interface to connect the RISC-V processor with the TinyML accelerator.

A future improvement is to introduce an AXI-based interface to enable communication between the accelerator and the Zynq Processing System.

This would allow the ARM Cortex-A9 processor to provide input data, control inference operations and retrieve results from the FPGA Programmable Logic.

## 12.3 Support for Larger Neural Networks

The current implementation uses an 8-4-3 Multi-Layer Perceptron architecture.

Future versions could support:

- Larger input dimensions.
- Additional hidden layers.
- More neurons per layer.
- Convolutional neural networks.
- More complex TinyML inference workloads.

This would help evaluate the scalability of the accelerator architecture.

## 12.4 Improved MAC Architecture

The current design uses a four-lane pipelined MAC unit.

Future improvements could explore:

- Increased MAC parallelism.
- Configurable datapath widths.
- Improved pipeline scheduling.
- Reduced inference latency.
- Better resource sharing.

These improvements could increase computational throughput while maintaining efficient FPGA resource utilization.

## 12.5 Configurable Fixed-Point Precision

The current accelerator uses fixed-point arithmetic for neural network computation.

Future versions could support configurable numerical precision, including INT8 and other low-precision formats.

This would allow evaluation of the trade-offs between numerical accuracy, computational performance and FPGA resource utilization.

## 12.6 Software-Controlled Neural Network Parameters

The current implementation uses predefined weights and biases stored in memory initialization files.

A future improvement is to enable software-controlled parameter loading.

This could allow the processor to update neural network parameters without requiring a new FPGA bitstream for every model change.

## 12.7 Integration with Machine Learning Frameworks

Future development could explore integration with model development and quantization frameworks.

A possible workflow would involve:

1. Training a neural network using a software framework.
2. Quantizing the trained model.
3. Extracting weights and biases.
4. Converting the parameters into FPGA-compatible memory initialization files.
5. Executing inference using the RV-TMAC accelerator.

This would help connect the hardware architecture with practical TinyML model development workflows.

## 12.8 Power and Energy Analysis

The current evaluation focuses primarily on FPGA resource utilization and timing performance.

Future work could include detailed power and energy measurements.

Potential evaluation parameters include:

- Dynamic power consumption.
- Static power consumption.
- Energy per inference.
- Performance per watt.
- Comparison with software-based inference.

These measurements would provide a more complete understanding of the accelerator's efficiency.

## 12.9 Performance Optimization

Further optimization could investigate:

- Critical-path reduction.
- Higher operating frequencies.
- Improved memory access scheduling.
- Reduced control overhead.
- Parallel execution of neural network operations.

These improvements could increase the overall performance of the RV-TMAC architecture.

## 12.10 Conclusion

RV-TMAC provides a foundation for exploring custom RISC-V processors and hardware-accelerated TinyML inference on FPGA platforms.

Future development can focus on AXI-based integration, larger neural networks, configurable MAC architectures, software-controlled parameters and power optimization.

These improvements could evolve RV-TMAC into a more flexible and scalable platform for embedded machine learning acceleration.
