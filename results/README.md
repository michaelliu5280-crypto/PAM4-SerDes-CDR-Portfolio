# Recorded simulation results

These CSV files transcribe the numerical results recorded during the Project 11 experiments. They are summary measurements, not raw simulation traces. Blank fields mean not applicable or not recorded. SER is stored as a fraction (0.005 = 0.5%).

- `jtf_results.csv`: TX-referenced sinusoidal tracking gain. Amplitudes and dB values are independently rounded from the displayed results. Threshold 5 has only one test point; no bandwidth is inferred for it.
- `cdr_parameter_results.csv`: early/late threshold and phase-step comparisons; 20,000-symbol tests with initialization included after the first 1,000 ignored symbols. SJ frequency is irrelevant when SJ is zero.
- `jitter_tolerance_comparison.csv`: representative fixed-amplitude comparison, not a measured tolerance limit or compliance mask. Clocked eye, first-order CDR, threshold 16, step 0.0078 UI.
- `frequency_offset_results.csv`: first- and second-order tests with 100 ppm offset and a zero-offset baseline. Phase estimates are visual readings, not calculated statistics. Zero-offset phase mean is a reference estimate from earlier plots; a matched-duration peak-to-peak estimate was not captured. No SJ; threshold 16; step 0.0078 UI.
- `ser_initialization_results.csv`: actual error counts and aligned symbol counts for the 80,000-symbol baseline. SER is calculated from those counts. Zero observed errors do not prove zero underlying SER. Under an independent, constant error probability assumption, the approximate one-sided 95% upper bound is 3/69979 = 4.29e-5.

Unless stated otherwise, the link is 56 GBaud PAM4 (112 Gbps), 16 samples per symbol, fixed 3-tap DFE, bang-bang CDR and a fixed random seed. Results are behavioral simulation outcomes, not hardware measurements or full specification sign-off.
