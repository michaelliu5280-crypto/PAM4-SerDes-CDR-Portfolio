%% Plot the recorded JTF results (no Simulink run required)
scriptDir = fileparts(mfilename('fullpath'));
T = readtable(fullfile(scriptDir,'..','results','jtf_results.csv'));
a = T(T.early_late_threshold == 16,:);
b = T(T.early_late_threshold == 5,:);
a = sortrows(a,'frequency_MHz');

figure;
semilogx(a.frequency_MHz,a.jtf_dB,'o-','LineWidth',1.5);
hold on;
semilogx(b.frequency_MHz,b.jtf_dB,'s','MarkerSize',8,'LineWidth',1.5);
plot([min(a.frequency_MHz),max(a.frequency_MHz)],[-3,-3],'--');
xlabel('SJ frequency (MHz)');
ylabel('TX-referenced tracking gain (dB)');
title('112 Gbps PAM4 - Jitter Transfer Characterization');
legend('Threshold 16','Threshold 5 (single test point)', ...
    '-3 dB relative to unity','Location','best');
grid on;
