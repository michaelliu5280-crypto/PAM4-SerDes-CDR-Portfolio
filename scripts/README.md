# MATLAB analysis scripts

## Reproduce the sinusoidal fit

1. Open the original Simulink model (`side11time.slx`, not included in this release; see [model configuration](../models/README.md)). MATLAB, Simulink and SerDes Toolbox are required for the simulation.
2. Set TX SJ amplitude and frequency in the model, select the appropriate symbol count, and run. The model must log the scalar DFECDR Phase signal through a To Workspace block named `CDRphase` in Timeseries format, returning `out.CDRphase`.
3. Open `JTF_analysis.m`. Set `f` and `Ain` to the actual values used by the latest simulation and execute the script. Changing `f` alone does not change an existing simulation output. The script fits the recorded phase over the documented analysis window; it does not control or verify the model's stimulus frequency.
4. For the baseline sweep, the original simulation lengths were 400,000 symbols at 1 MHz, 200,000 at 2 MHz, 80,000 at 5 MHz, and 20,000 at 10–200 MHz. The recorded results are in `../results/jtf_results.csv`.

## Plot recorded results

Run `plot_jtf_response.m` to recreate the TX-referenced tracking response on a logarithmic frequency axis from the recorded CSV. The threshold-5 result is displayed as a single point, not an interpolated curve.

The fitting script is adapted from the experiment code, with input checks and a fit residual metric added. The plotting script is a new convenience script. Neither revised script has been executed in MATLAB in this packaging environment.
