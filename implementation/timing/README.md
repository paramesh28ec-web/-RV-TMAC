# Timing Analysis

This directory contains the timing analysis results for the RV-TMAC (RISC-V Based TinyML Neural Network Inference and MAC Acceleration Engine) implemented on the PYNQ-Z2 FPGA.

## Clock Configuration

| Parameter | Value |
|---|---:|
| Target Clock Frequency | 125 MHz |
| Clock Period | 8 ns |
| FPGA Board | PYNQ-Z2 |
| FPGA Device | XC7Z020-1CLG400 |

## Timing Summary

The following results were obtained from the routed implementation with ILA debugging enabled.

| Timing Metric | Result |
|---|---:|
| Worst Negative Slack (WNS) | +0.431 ns |
| Total Negative Slack (TNS) | 0 ns |
| Worst Hold Slack (WHS) | +0.047 ns |
| Total Hold Slack (THS) | 0 ns |
| Worst Pulse Width Slack (WPWS) | +2.750 ns |

## Timing Analysis

- Positive WNS indicates that the design meets the setup timing requirement.
- Zero TNS indicates that there are no setup timing violations.
- Positive WHS indicates that the design meets the hold timing requirement.
- Zero THS indicates that there are no hold timing violations.
- Positive WPWS indicates that the pulse-width requirement is satisfied.

The routed design successfully meets the configured timing requirements at 125 MHz.


<img width="615" height="149" alt="image" src="https://github.com/user-attachments/assets/00d1ef02-9626-4206-a5b8-56aa65eac4c4" />
