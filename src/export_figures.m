%% Export all project figures to PNG
%  Run this script from the src/ folder
%  Figures are saved to ../figures/

clear all; close all; clc

%% Load data
data_path = fullfile(fileparts(mfilename('fullpath')), '..', 'data', 'GEI1055_Data_misession_2025.mat');
load(data_path)

fig_dir = fullfile(fileparts(mfilename('fullpath')), '..', 'figures');
if ~exist(fig_dir, 'dir'), mkdir(fig_dir); end

N = length(Micro_1);
t = (0:N-1) / Fs;

%% Figure 1 — Time domain signals
fig1 = figure('Visible','off','Position',[100 100 900 600]);
subplot(3,1,1);
plot(t, Music_parfait, 'b'); grid on;
title('Signal parfait : musique sans interférences (Music\_parfait)');
xlabel('Temps (s)'); ylabel('Amplitude'); xlim([0 1.5]);
subplot(3,1,2);
plot(t, Micro_1, 'r'); grid on;
title('Musique + Hélicoptère (Micro\_1)');
xlabel('Temps (s)'); ylabel('Amplitude'); xlim([0 1.5]);
subplot(3,1,3);
plot(t, Micro_2, 'k'); grid on;
title('Moteur hélicoptère (Micro\_2)');
xlabel('Temps (s)'); ylabel('Amplitude'); xlim([0 1.5]);
exportgraphics(fig1, fullfile(fig_dir,'fig1_time_domain_signals.png'), 'Resolution',150);

%% Figure 2 — Frequency domain spectra
L = length(Music_parfait);
f = Fs * (0:floor(L/2)) / L;
get_spectre = @(x) 2 * abs(x(1:floor(L/2)+1) / L);
Spectre_Music = get_spectre(fft(Music_parfait));
Spectre_M1    = get_spectre(fft(Micro_1));
Spectre_M2    = get_spectre(fft(Micro_2));

fig2 = figure('Visible','off','Position',[100 100 900 600]);
subplot(3,1,1); plot(f, Spectre_Music); grid on;
title('Spectre : Musique (Référence)'); xlabel('Fréquence (Hz)'); ylabel('Amplitude');
subplot(3,1,2); plot(f, Spectre_M1); grid on;
title('Spectre : Micro 1 (Mélange)'); xlabel('Fréquence (Hz)'); ylabel('Amplitude');
subplot(3,1,3); plot(f, Spectre_M2); grid on;
title('Spectre : Micro 2 (Bruit)'); xlabel('Fréquence (Hz)'); ylabel('Amplitude');
exportgraphics(fig2, fullfile(fig_dir,'fig2_frequency_spectra.png'), 'Resolution',150);

%% Figure 3 — High-pass filter vs reference
fc = 1000;
[b,a] = butter(4, fc/(Fs/2), 'high');
Micro_1_FilreNum = filter(b, a, Micro_1);

fig3 = figure('Visible','off','Position',[100 100 900 350]);
hold on;
plot(t, Music_parfait,    'b', 'LineWidth', 1.5);
plot(t, Micro_1_FilreNum, 'r', 'LineWidth', 1);
hold off; grid on;
xlabel('Temps (s)'); ylabel('Amplitude');
title('Comparaison Temporelle : Musique parfait vs Filtre Passe-Haut (Butterworth 4e ordre, 1 kHz)');
legend('Music\_parfait (Référence)', 'Micro\_1\_FilreNum (Résultat)', 'Location','best');
exportgraphics(fig3, fullfile(fig_dir,'fig3_highpass_filter_result.png'), 'Resolution',150);

%% Figure 4 — Simple subtraction time domain
Son_Sous = Micro_1 - Micro_2;

fig4 = figure('Visible','off','Position',[100 100 900 350]);
hold on;
plot(t, Micro_1,       'g');
plot(t, Son_Sous,      'r');
plot(t, Music_parfait, 'b', 'LineWidth', 1.5);
hold off; grid on;
title('Évaluation de la Soustraction simple (Domaine Temporel)');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Son\_Sous', 'Music\_parfait', 'Location','best');
exportgraphics(fig4, fullfile(fig_dir,'fig4_subtraction_time.png'), 'Resolution',150);

%% Figure 5 — Simple subtraction frequency domain
Spectre_Sous = get_spectre(fft(Son_Sous));
fig5 = figure('Visible','off','Position',[100 100 900 350]);
hold on;
plot(f, Spectre_Sous,  'b', 'LineWidth', 1);
plot(f, Spectre_Music, 'r', 'LineWidth', 1.2);
hold off; grid on;
xlabel('Fréquence (Hz)'); ylabel('Amplitude');
title('Analyse Spectrale : Efficacité de la Soustraction simple');
legend('Son\_Sous', 'Music\_parfait');
exportgraphics(fig5, fullfile(fig_dir,'fig5_subtraction_spectrum.png'), 'Resolution',150);

%% LMS Learning Phase
Nw = 3; mu = 0.01;
w  = zeros(Nw, 1);
W_history   = zeros(Nw, N);
Music_lms_1 = zeros(N, 1);
err_lms     = zeros(N, 1);

for n = Nw : N
    x_vec = Micro_2(n : -1 : n - Nw + 1);
    y = w' * x_vec;
    Music_lms_1(n) = Micro_1(n) - y;
    w = w + mu * Music_lms_1(n) * x_vec;
    err_lms(n) = Music_lms_1(n) - Music_parfait(n);
    W_history(:, n) = w;
end

%% Figure 6 — LMS learning curve (squared error)
fig6 = figure('Visible','off','Position',[100 100 900 350]);
plot(1:length(err_lms), err_lms.^2, 'b');
grid on;
title('Courbe d''apprentissage LMS : Erreur Quadratique Instantanée');
xlabel('Itérations (n)'); ylabel('Erreur Quadratique');
xlim([0 length(err_lms)]);
exportgraphics(fig6, fullfile(fig_dir,'fig6_lms_learning_curve.png'), 'Resolution',150);

%% Figure 7 — LMS coefficient evolution
fig7 = figure('Visible','off','Position',[100 100 900 350]);
plot((0:N-1)/Fs, W_history', 'LineWidth', 1.5);
grid on;
title('Évolution des coefficients du filtre LMS');
xlabel('Temps (s)'); ylabel('Amplitude des Coefficients');
legend('w_1(n)', 'w_2(n)', 'w_3(n)', 'Location','best');
exportgraphics(fig7, fullfile(fig_dir,'fig7_lms_coefficients.png'), 'Resolution',150);

%% Figure 8 — LMS learning result
fig8 = figure('Visible','off','Position',[100 100 900 350]);
hold on;
plot(t, Micro_1,       'g');
plot(t, Music_lms_1,   'r', 'LineWidth', 1);
plot(t, Music_parfait, 'b', 'LineWidth', 1.5);
hold off; grid on;
title('Résultat LMS Phase Apprentissage : Micro\_1 vs Music\_lms\_1 vs Music\_parfait');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Music\_lms\_1 (LMS apprent.)', 'Music\_parfait', 'Location','best');
exportgraphics(fig8, fullfile(fig_dir,'fig8_lms_learning_result.png'), 'Resolution',150);

%% LMS Estimation Phase
w_final     = w;
Music_lms_2 = zeros(N, 1);
for n = Nw : N
    x_vec = Micro_2(n : -1 : n - Nw + 1);
    Music_lms_2(n) = Micro_1(n) - w_final' * x_vec;
end

%% Figure 9 — LMS estimation result
fig9 = figure('Visible','off','Position',[100 100 900 350]);
hold on;
plot(t, Micro_1,       'g');
plot(t, Music_lms_2,   'r', 'LineWidth', 1);
plot(t, Music_parfait, 'b', 'LineWidth', 1.5);
hold off; grid on;
title('Résultat LMS Phase Estimation : Micro\_1 vs Music\_lms\_2 vs Music\_parfait');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Music\_lms\_2 (LMS estim.)', 'Music\_parfait', 'Location','best');
exportgraphics(fig9, fullfile(fig_dir,'fig9_lms_estimation_result.png'), 'Resolution',150);

%% Figure 10 — Error comparison bar chart
Energie_Ref    = sum(Music_parfait.^2);
calc_err       = @(s) sum((s - Music_parfait).^2) / Energie_Ref;
errors = [calc_err(Micro_1), calc_err(Son_Sous), calc_err(Micro_1_FilreNum), ...
          calc_err(Music_lms_1), calc_err(Music_lms_2)];
labels = {'Raw Signal','Subtraction','High-Pass Filter','LMS Learning','LMS Estimation'};

fig10 = figure('Visible','off','Position',[100 100 900 420]);
b_chart = bar(errors, 'FaceColor','flat');
b_chart.CData = [0.8 0.2 0.2; 0.9 0.6 0.1; 0.9 0.8 0.1; 0.2 0.6 0.9; 0.1 0.7 0.3];
set(gca,'XTickLabel', labels, 'XTickLabelRotation', 20);
ylabel('Relative Error (normalized)');
title('Relative Error Comparison — All 5 Methods');
grid on;
for k = 1:5
    text(k, errors(k)+0.5, sprintf('%.1f%%', errors(k)*100), ...
         'HorizontalAlignment','center','FontWeight','bold','FontSize',9);
end
exportgraphics(fig10, fullfile(fig_dir,'fig10_error_comparison.png'), 'Resolution',150);

fprintf('\nAll figures exported to: %s\n', fig_dir);
fprintf('Done!\n');
