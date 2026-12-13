%% Jitter tracking analysis from Simulink phase output
% Run the model with matching TX SJ frequency and amplitude BEFORE this script.
% Required: out.CDRphase, a timeseries logged from the DFECDR Phase port.
% Time is in seconds and phase is in UI. Use a continuous, non-wrapping
% phase interval for this fit (the tested SJ cases stay within one UI).
% Gain is referenced to configured TX SJ, not measured CDR-input jitter.

f = 20e6;             % Must match Tx_Sj_Frequency in the latest simulation (Hz)
Ain = 0.1;            % Must match configured TX SJ amplitude (UI)

% Reproduce the analysis windows used for the documented experiments.
switch f
    case 1e6
        tStart = 1000e-9; tStop = 7000e-9;
    case 2e6
        tStart = 500e-9;  tStop = 3500e-9;
    case 5e6
        tStart = 200e-9;  tStop = 1400e-9;
    otherwise
        tStart = 50e-9;   tStop = 350e-9;
end

assert(exist('out','var') == 1, ...
    'Run Simulink first to create the simulation output variable out.');
assert(f > 0 && Ain > 0, 'Frequency and input amplitude must be positive.');
t = out.CDRphase.Time;
phase = squeeze(out.CDRphase.Data);
t = t(:);
phase = phase(:);
assert(numel(t) == numel(phase), 'Phase and time lengths do not match.');
assert(all(isfinite(t)) && all(isfinite(phase)), 'Non-finite logged data.');
assert(all(diff(t) > 0), 'Expected strictly increasing sample times.');
assert(t(1) <= tStart && t(end) >= tStop, ...
    'Simulation is too short for the selected analysis window.');

idx = t >= tStart & t < tStop;
ts = t(idx);
ps = phase(idx);
assert(numel(ts) >= 3 && (tStop-tStart)*f >= 3-1e-9, ...
    'Use an analysis window covering at least three SJ periods.');
assert(all(abs(diff(ps)) < 0.5), ...
    'Phase appears to wrap; choose a suitable phase interval first.');

% Least-squares sinusoidal fitting with an independent DC term.
X = [sin(2*pi*f*ts), cos(2*pi*f*ts), ones(size(ts))];
b = X \ ps;
Aout = hypot(b(1), b(2));
JTF = 20*log10(Aout/Ain);
fitted = X*b;
fitRMSE = sqrt(mean((ps-fitted).^2));

fprintf('Frequency = %.1f MHz\n', f/1e6);
fprintf('Input Amplitude = %.4f UI\n', Ain);
fprintf('CDR Amplitude = %.4f UI\n', Aout);
fprintf('JTF = %.4f dB\n', JTF);
fprintf('Fit RMSE = %.6f UI\n', fitRMSE);
fprintf('Verify the fitted frequency against the latest Simulink run.\n');

figure;
plot(ts*1e9, ps);
hold on;
plot(ts*1e9, fitted, 'r', 'LineWidth', 2);
xlabel('Time (ns)');
ylabel('CDR Phase (UI)');
legend('CDR Phase','Fitted Sinusoid','Location','best');
title(sprintf('CDR Jitter Tracking - %.0f MHz', f/1e6));
grid on;
