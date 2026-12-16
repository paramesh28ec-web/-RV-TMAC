# 6. Memory-Mapped I/O (MMIO) Interface

## 6.1 Introduction

The Memory-Mapped I/O (MMIO) interface provides communication between the RISC-V processor and the hardware accelerators.

Instead of using dedicated processor instructions for accelerator control, the system assigns specific memory addresses to hardware registers. The processor can access these registers using standard load (`LW`) and store (`SW`) instructions.

In RV-TMAC, MMIO is used to:
- Supply input features to the TinyML accelerator.
- Start neural network inference.
- Monitor inference completion.
- Read the predicted class.
- Retrieve the output scores.

## 6.2 TinyML Accelerator Register Map

The TinyML accelerator is mapped to the address region beginning at `0x2000`.

| Register | Address | Offset | Description |
|---|---:|---:|---|
| Input Feature 0 | `0x2000` | `0x00` | First input feature |
| Input Feature 1 | `0x2004` | `0x04` | Second input feature |
| Input Feature 2 | `0x2008` | `0x08` | Third input feature |
| Input Feature 3 | `0x200C` | `0x0C` | Fourth input feature |
| Input Feature 4 | `0x2010` | `0x10` | Fifth input feature |
| Input Feature 5 | `0x2014` | `0x14` | Sixth input feature |
| Input Feature 6 | `0x2018` | `0x18` | Seventh input feature |
| Input Feature 7 | `0x201C` | `0x1C` | Eighth input feature |
| Start Register | `0x2020` | `0x20` | Starts inference |
| Status Register | `0x2024` | `0x24` | Reports accelerator status |
| Predicted Class | `0x2028` | `0x28` | Stores the predicted class |
| Output Score 0 | `0x202C` | `0x2C` | First output neuron score |
| Output Score 1 | `0x2030` | `0x30` | Second output neuron score |
| Output Score 2 | `0x2034` | `0x34` | Third output neuron score |

Each input feature is stored in a separate 32-bit MMIO register. The feature values are represented using signed 16-bit fixed-point data.

**Note:** The exact handling of the upper 16 bits of each input register should be confirmed against the final RTL.

## 6.3 Input Feature Loading

The neural network accepts eight input features.

The RISC-V processor writes each feature into its corresponding MMIO register using store-word instructions.

The input register addresses are separated by four bytes because each register occupies one 32-bit word.

The address of an input feature can be calculated as:

$$
Address = Base\ Address + 4 \times Feature\ Index
$$

Where:

- Base address = `0x2000`
- Feature index = 0 to 7
- Register width = 32 bits

## 6.4 Starting Inference

After loading all eight input features, the processor writes to the start register at address `0x2020`.

This write operation initiates neural network inference in the TinyML accelerator.

The accelerator then performs:
1. Hidden-layer computation.
2. ReLU activation.
3. Output-layer computation.
4. Output score generation.
5. Argmax-based class selection.

The processor does not need to execute the neural network calculations itself. These operations are performed by the hardware accelerator.

## 6.5 Status Monitoring

After starting inference, the processor reads the status register at address `0x2024`.

The processor repeatedly checks the status register until the accelerator indicates that inference has completed.

The current instruction ROM uses the following polling sequence:

```assembly
LW   x3, 36(x1)       # Read status register
ANDI x3, x3, 2        # Check completion bit
BEQ  x3, x0, -8       # Repeat while not complete
```

Here, `x1` contains the TinyML accelerator base address (`0x2000`).

The completion check uses a mask of `2`, corresponding to bit 1 of the status register.

**Implementation detail to verify:** Confirm the complete status-register bit definitions and the exact conditions under which the completion bit is asserted and cleared.

## 6.6 Reading Inference Results

Once inference is complete, the processor reads the results from the accelerator's output registers.

The three output scores correspond to the three output neurons of the neural network.

The predicted class is stored separately.

| Result | Register | Address |
|---|---|---:|
| Predicted Class | Class Register | `0x2028` |
| Output Score 0 | Score Register 0 | `0x202C` |
| Output Score 1 | Score Register 1 | `0x2030` |
| Output Score 2 | Score Register 2 | `0x2034` |

The processor uses load-word instructions to retrieve these values.

## 6.7 Complete Processor-to-Accelerator Communication Sequence

The complete inference communication sequence is:

```text
          RISC-V PROCESSOR
                 |
                 |
       Write 8 Input Features
                 |
                 v
       TinyML Input Registers
                 |
                 |
       Write to Start Register
                 |
                 v
        TinyML Accelerator
                 |
                 |
        Neural Network Execution
                 |
                 v
          Status Register
                 |
                 |
       Processor Polls Status
                 |
          Inference Complete
                 |
                 v
       Read Predicted Class
                 |
                 v
        Read Output Scores
                 |
                 v
          Results Available
```

This arrangement allows the processor to control the accelerator through memory-mapped registers without directly performing the computationally intensive neural network operations.

## 6.8 Separate MAC MMIO Peripheral

In addition to the TinyML accelerator interface, the processor hierarchy contains a separate MAC MMIO peripheral.

Its register region is mapped from `0x1000` to `0x101C`.

This peripheral provides a separate interface to the pipelined MAC unit.

The TinyML accelerator also contains its own pipelined MAC instance, which performs the multiply-accumulate operations required by neural network inference.

The separate MAC MMIO peripheral is not used by the current neural network inference instruction sequence.

## 6.9 Summary

The MMIO interface provides a simple communication mechanism between the RISC-V processor and the TinyML accelerator.

It separates processor control operations from accelerator computation and enables the processor to load input features, initiate inference, monitor execution and retrieve results.

This interface forms an important part of the RV-TMAC architecture by connecting the software-controlled processor with the hardware-accelerated neural network engine.
