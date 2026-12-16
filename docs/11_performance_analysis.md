# 11. Performance Analysis

## 11.1 Introduction

Performance analysis evaluates the FPGA resource utilization and timing characteristics of the RV-TMAC architecture.

The implementation was evaluated using AMD Vivado 2024.1 targeting the PYNQ-Z2 FPGA board.

The analysis focuses on:

- FPGA logic resource utilization.
- Register utilization.
- Block RAM utilization.
- DSP utilization.
- Timing performance.
- Operating clock frequency.

## 11.2 FPGA Resource Utilization

The following table presents the resource utilization of the implemented RV-TMAC design.

The reported values are from the ILA-enabled routed implementation.

| Resource | Used | Available | Utilization |
|---|---:|---:|---:|
| Slice LUTs | 3,986 | 53,200 | 7.49% |
| Slice Registers | 4,893 | 106,400 | 4.60% |
| Block RAM Tiles | 6 | 140 | 4.29% |
| DSPs | 10 | 220 | 4.55% |
| Slices | 2,052 | 13,300 | 15.43% |

The implementation uses a relatively small proportion of the available FPGA resources.

The DSP blocks support hardware multiplication and accumulation, while LUTs and registers implement the processor, control logic and accelerator datapaths.

Block RAM resources support the internal memory requirements of the design.

## 11.3 Timing Analysis

The design operates with a main clock frequency of 125 MHz.

The corresponding clock period is:

$$
T = \frac{1}{125 \times 10^6}
$$

$$
T = 8\ ns
$$

The following timing results were obtained from the routed implementation.

| Timing Parameter | Result |
|---|---:|
| Worst Negative Slack (WNS) | +0.431 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.047 ns |
| Total Hold Slack (THS) | 0 ns |
| Worst Pulse Width Slack (WPWS) | +2.750 ns |

The positive WNS indicates that the reported implementation meets its setup timing requirement.

The zero TNS indicates that there are no setup timing violations in the reported design.

The positive WHS and zero THS indicate that the reported design also meets its hold timing requirements.

## 11.4 Timing Interpretation

The Worst Negative Slack (WNS) represents the difference between the required and actual arrival times of the critical setup path.

A positive WNS indicates that the path meets its required timing.

For RV-TMAC:

$$
WNS = +0.431\ ns
$$

The design therefore has a positive setup timing margin of 0.431 ns in the reported implementation.

The Worst Hold Slack (WHS) is also positive:

$$
WHS = +0.047\ ns
$$

This indicates that the reported implementation satisfies its hold timing requirement.

## 11.5 Clock Frequency

The main operating clock frequency is 125 MHz.

The clock period is 8 ns.

The positive timing slack indicates that the design meets the timing constraints at the configured operating frequency.

The reported timing results do not, by themselves, establish the maximum achievable operating frequency of the design.

## 11.6 Resource Utilization Observations

The implementation results provide the following observations:

- LUT utilization is 7.49%.
- Register utilization is 4.60%.
- Block RAM utilization is 4.29%.
- DSP utilization is 4.55%.
- Slice utilization is 15.43%.

The relatively low utilization of the available FPGA resources leaves room for potential architectural expansion.

Future improvements could explore additional processing elements, larger neural networks, more parallel MAC units or additional hardware accelerators.

## 11.7 Implementation Configuration

The reported utilization and timing results correspond to the ILA-enabled routed implementation.

The ILA adds hardware resources for internal signal monitoring and debugging.

Therefore, these figures represent the complete debug-enabled implementation rather than an isolated measurement of the accelerator alone.

## 11.8 Performance Summary

| Parameter | Result |
|---|---|
| FPGA Platform | PYNQ-Z2 |
| FPGA Device | XC7Z020-1CLG400 |
| Clock Frequency | 125 MHz |
| Clock Period | 8 ns |
| LUT Utilization | 7.49% |
| Register Utilization | 4.60% |
| BRAM Utilization | 4.29% |
| DSP Utilization | 4.55% |
| Slice Utilization | 15.43% |
| Worst Negative Slack | +0.431 ns |
| Total Negative Slack | 0 ns |

## 11.9 Conclusion

The RV-TMAC implementation demonstrates that a custom RISC-V processor and TinyML accelerator can be integrated within the PYNQ-Z2 FPGA while using a relatively small proportion of the available hardware resources.

The routed implementation meets its reported setup and hold timing requirements at 125 MHz.

The results provide a baseline for future architectural improvements, including increased parallelism, larger neural networks and additional hardware acceleration capabilities.
