# Model configuration and release status

The original `side11time.slx` was created from SerDes Designer and instrumented for the time-domain experiments. It uses MathWorks toolbox components. The binary model is intentionally not included in this release pending confirmation of applicable redistribution rights and a clean-environment execution check. This document provides the recorded configuration, not a complete executable reconstruction.

## Final saved baseline (static inspection)

| Parameter | Saved value |
|---|---|
| Nominal data rate | 112 Gbps PAM4 |
| Symbol time | 17.857 ps |
| Samples per symbol | 16 |
| Signaling | Differential |
| Target BER | 0.001 |
| TX | Pass-through (no FFE) |
| Analog channel | Loss model, 3 dB at 28 GHz |
| CTLE mode | Fixed |
| CTLE specification | DC Gain and Peaking Gain |
| CTLE ConfigSelect | 3 (saved parameter value) |
| CTLE DC Gain list | `[0 -2 -4 -6]` dB |
| CTLE Peaking Gain list | `[0 2 4 6]` dB |
| CTLE Peaking Frequency | 28 GHz |
| DFE mode | Fixed |
| DFE tap weights | `[0.0162 0.0485 0.0054]` |
| CDR | First-order, BangBang |
| Phase offset / reference offset | 0 UI / 0 ppm |
| Early/late count threshold | 16 |
| Clock phase step | 0.0078 UI |
| Stimulus | Random Symbols |
| Random seed | 1431655765 |
| Number of symbols | 80,000 |
| Ignored symbols | 10,000 |
| TX SJ | 0 UI (final steady-state experiment) |

The saved baseline is the final steady-state SER experiment, not the configuration of every experiment. The previous error-distribution measurement used 1,000 ignored symbols. The first-/second-order CDR comparison used 80,000 symbols, 1,000 ignored symbols, 100 ppm (and 0 ppm baseline), and no injected SJ. Second-order tests used frequency tracking update 16 and frequency step ramp 3000; the gain values are documented in the results CSV.

## Experiment settings

See the [recorded results](../results/) and [analysis scripts](../scripts/) for jitter amplitude, frequencies, CDR settings, and measurement windows. In particular, the JTF sweep used 0.1 UI TX SJ, first-order CDR, and 20,000–400,000 symbols depending on frequency. Each frequency required a fresh simulation before fitting the phase log. The original toolbox license and an appropriate MATLAB/Simulink installation are required to reconstruct the simulation.

The configuration was inspected from the saved model rather than re-simulated. No claim of independent reproducibility is made.
