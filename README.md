# 112 Gbps PAM4 SerDes Receiver & CDR Characterization

**MATLAB · Simulink · SerDes Toolbox · Digital Communication**

A behavioral simulation project investigating receiver equalization, bang-bang clock and data recovery (CDR), jitter transfer, frequency-offset compensation, and symbol-error behavior in a 56 GBaud PAM4 link.

## Key results

| Experiment | Observed result |
|---|---|
| Jitter tracking at 200 MHz | +14.61 dB tracking gain after reducing the early/late count threshold from 16 to 5 |
| Frequency offset (100 ppm) | SER decreased from 0.72% to 0.37% using second-order instead of first-order CDR (48.6% relative reduction) |
| Jitter sensitivity | At 0.25 UI SJ, SER was 0.60% at 5 MHz and 5.17% at 100 MHz |
| Receiver initialization | 392 observed errors before exclusion of the initialization interval; zero observed errors over 69,979 evaluated steady-state symbols |

These are behavioral simulation results under the recorded test conditions, not hardware measurements or compliance claims.

## 1. System architecture

```text
PAM4 Stimulus + Sinusoidal Jitter
                |
         TX Pass-through
                |
       Analog Channel (Loss Model)
                |
               CTLE
                |
       3-tap Fixed DFE + CDR
                |
        PAM4 Symbol Decision
                |
            SER Analysis
```

The final saved model uses a pass-through TX without an FFE block. Its RX contains a CTLE and a fixed three-tap DFE with bang-bang CDR. The model was exported from SerDes Designer and instrumented in Simulink to observe phase and frequency-loop behavior.

![Receiver architecture](figures/rx_architecture.png)

| Parameter | Configuration |
|---|---|
| Nominal data rate / symbol rate | 112 Gbps / 56 GBaud |
| Modulation / signaling | PAM4 / differential |
| Unit interval / samples per symbol | 17.857 ps / 16 |
| Channel | Built-in loss model, 3 dB at 28 GHz |
| TX equalization | None (pass-through) |
| RX equalization | CTLE + 3-tap fixed DFE |
| Phase detector | Bang-bang |
| CDR architecture | First-order / second-order |
| Tools | MATLAB R2026a, Simulink, SerDes Toolbox |

See [model configuration and release status](models/README.md) for the saved baseline and test settings.

## 2. Time-domain analysis and CDR parameters

Statistical analysis and clocked time-domain eye diagrams were compared to investigate dynamic receiver behavior. Changing early/late count threshold and phase step exposed trade-offs between tracking capability, phase quantization, and hunting jitter.

![Time-domain eye](figures/time_domain_eye.png)

| Threshold | Step (UI) | SER without SJ | SER at 100 MHz SJ |
|---:|---:|---:|---:|
| 32 | 0.0078 | 2.07% | Not tested |
| 16 | 0.0078 | 2.07% | 2.38% |
| 5 | 0.0078 | 1.75% | 2.16% |
| 16 | 0.0156 | 1.97% | 2.36% |

The comparisons use 20,000 symbols and include some initialization errors. Lowering the threshold improved tracking at the tested frequency, while a larger step reduced phase adjustment resolution. Neither parameter is universally optimal.

## 3. Jitter transfer characterization

Logged recovered clock phase was fitted with a least-squares sinusoid in MATLAB:

```text
phase(t) = C + a*sin(2*pi*f*t) + b*cos(2*pi*f*t)
Aout     = sqrt(a^2 + b^2)
Gain_dB  = 20*log10(Aout/Ain)
```

The reference amplitude `Ain` is the configured TX sinusoidal jitter (SJ), not a directly measured CDR input phase.

![Sinusoidal fitting of CDR phase](figures/sinusoidal_fitting.png)

![Measured jitter transfer response](figures/jtf_response.png)

| Frequency (MHz) | CDR amplitude (UI) | Tracking gain (dB) |
|---:|---:|---:|
| 1 | 0.0910 | -0.8230 |
| 2 | 0.0867 | -1.2373 |
| 5 | 0.0773 | -2.2375 |
| 10 | 0.0598 | -4.4606 |
| 20 | 0.0418 | -7.5680 |
| 50 | 0.0172 | -15.2704 |
| 100 | 0.0081 | -21.8311 |
| 200 | 0.0027 | -31.3832 |

Baseline: threshold 16, step 0.0078 UI, TX SJ amplitude 0.1 UI. The 200 MHz threshold-5 test produced -16.7766 dB, a 14.61 dB improvement. The baseline response exhibits low-pass tracking behavior, with an estimated unity-referenced -3 dB crossing of 6.34 MHz. This is a finite-amplitude TX-referenced estimate, not a verified small-signal loop bandwidth.

## 4. Jitter sensitivity (JTOL concept study)

Two representative frequencies were tested at 0.25 UI SJ using the same 80,000-symbol configuration.

| Metric | 5 MHz | 100 MHz |
|---|---:|---:|
| Eye width center (ps) | 3.6009 | 0.0472 |
| COM (dB) | 1.9221 | 0.0158 |
| VEC (dB) | 13.7119 | 44.7820 |
| SER | 0.60% | 5.17% |

**5 MHz**

![Low-frequency jitter](figures/jitter_5MHz.png)

**100 MHz**

![High-frequency jitter](figures/jitter_100MHz.png)

The maximum sinusoidal phase-change rate, `2*pi*f*A`, increases with frequency and amplitude. The observed high-frequency SER was 8.62 times the low-frequency SER. This experiment illustrates jitter sensitivity; it does not establish a full JTOL mask or tolerance limit.

## 5. Frequency-offset compensation

First-order and second-order CDR were compared under a fixed 100 ppm reference offset, with no injected SJ and 80,000 symbols.

| Metric | First order, 0 ppm | First order, 100 ppm | Second order, 100 ppm |
|---|---:|---:|---:|
| Mean phase (UI, visual estimate) | 0.440 | 0.535 | 0.445 |
| COM (dB) | 5.2326 | 1.4757 | 4.8493 |
| VEC (dB) | 6.8584 | 15.3901 | 7.3534 |
| SER | 0.50% | 0.72% | 0.37% |

**First-order CDR, 100 ppm**

![First-order CDR](figures/first_order_cdr.png)

**Second-order CDR, 100 ppm**

![Second-order CDR](figures/second_order_cdr.png)

Second-order frequency tracking reduced the observed sampling-phase shift and improved SER by 48.6% relative to the first-order 100 ppm result.

Reducing the second-order frequency tracking gain from 0.00048828125 to 0.0001220703125 reduced the visually estimated recovered phase peak-to-peak variation from approximately 0.130 to 0.065 UI, but SER increased from 0.37% to 0.48%. This demonstrates the interaction between the phase and frequency loops, not a universal gain optimum.

![Frequency estimate](figures/frequency_estimate.png)

## 6. Receiver initialization and steady-state SER

Increasing simulation duration from 20,000 to 80,000 symbols reduced the observed SER without substantially changing the estimated error count. Inspection of the symbol-error distribution showed that errors were concentrated during initialization. PAM4 decision-threshold convergence and CDR acquisition are potential contributing factors; their individual contributions were not isolated.

| Metric | Initial measurement | Steady-state measurement |
|---|---:|---:|
| Simulated symbols | 80,000 | 80,000 |
| Ignored symbols | 1,000 | 10,000 |
| Delay removed | 21 | 21 |
| Evaluated symbols | 78,979 | 69,979 |
| Observed errors | 392 | 0 |
| Observed SER | 0.496% | 0% |

![Transient errors](figures/ser_transient.png)

![Steady-state measurement](figures/ser_steady_state.png)

Changing the measurement window does not repair the initialization errors. Under an independent and constant error-probability assumption, the approximate one-sided 95% upper SER bound for 69,979 error-free observations is 4.29e-5. Zero observed errors do not establish a true zero SER or an ultra-low BER.

## 7. Project resources and reproduction

| Resource | Contents |
|---|---|
| [MATLAB scripts](scripts/) | Sinusoidal fitting and JTF plotting |
| [Results](results/) | Recorded numerical summary CSVs |
| [Figures](figures/) | Original simulation screenshots and reconstructed JTF plot |
| [Model configuration](models/README.md) | Saved baseline configuration and experiment guidance |
| [Technical report (PDF)](docs/Project11_SerDes_CDR_Final_Report.pdf) | Detailed technical report (Chinese) |

To recreate the recorded JTF plot, run `scripts/plot_jtf_response.m` in MATLAB. The fitting script uses `out.CDRphase` from a matching time-domain simulation; changing the MATLAB fitting frequency alone does not change the simulation stimulus. The binary Simulink model is withheld from this release pending redistribution-rights and clean-environment checks. The revised scripts have not been executed in MATLAB after packaging; the CSV files are recorded summary data, not raw waveforms.

## 8. Scope and limitations

- Behavioral modeling with commercial toolbox components, not a custom transistor-level or RTL CDR implementation.
- TX-referenced, amplitude-dependent jitter transfer estimate; the CDR input phase and residual timing error were not directly measured.
- Representative jitter sensitivity experiments, not full JTOL compliance or full-corner sign-off.
- Scope-based phase and frequency estimates are approximate; the `FreqEstimate` scale is not independently verified.
- The Designer-to-Simulink statistical eye-height discrepancy remains unresolved.
- Finite observations cannot establish ultra-low BER; initialization errors remain a separate result.
- The final saved model was statically inspected; independent execution and public redistribution of the model have not been verified.

**Project status:** Receiver characterization experiments completed; publication and reproducibility scope stated above.
