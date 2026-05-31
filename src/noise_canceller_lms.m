%% GEI-1055 — Noise Cancellation: Music vs Helicopter
%  Adaptive interference cancellation using the LMS algorithm
%  Authors : Ngomen Ulruch Marcial, Nya Yatat Frank Armand
%  Course  : GEI-1055 Signaux et systèmes linéaires — UQTR, Automne 2025
%  Score   : 98 / 100

clear all; close all; clc

%% =========================================================
%  1. Load Data
% ==========================================================
load('GEI1055_Data_misession_2025.mat')
% Signals:
%   Music_parfait : clean music (no helicopter)
%   Micro_1       : music + helicopter noise (inside helicopter)
%   Micro_2       : helicopter noise only (near motor)
%   Fs            : sampling frequency

%% =========================================================
%  Q1 — Time-Domain Plots (Figure 1)
% ==========================================================
N = length(Micro_1);
t = (0:N-1) / Fs;

figure(1);
subplot(3,1,1);
plot(t, Music_parfait, 'b');
grid on;
title('Signal parfait : musique sans interférences (Music\_parfait)');
xlabel('Temps (s)'); ylabel('Amplitude');
xlim([0 1.5]);

subplot(3,1,2);
plot(t, Micro_1, 'r');
grid on;
title('Musique + Hélicoptère (Micro\_1)');
xlabel('Temps (s)'); ylabel('Amplitude');
xlim([0 1.5]);

subplot(3,1,3);
plot(t, Micro_2, 'k');
grid on;
title('Moteur hélicoptère (Micro\_2)');
xlabel('Temps (s)'); ylabel('Amplitude');
xlim([0 1.5]);

%% =========================================================
%  Q2 — Audio Playback
% ==========================================================
disp('==> Son Musique')
p = audioplayer(Music_parfait, Fs);
play(p);
pause

disp('==> Son Micro_1')
p_Micro_1 = audioplayer(Micro_1, Fs);
play(p_Micro_1);
pause

disp('==> Son Micro_2')
p_Micro_2 = audioplayer(Micro_2, Fs);
play(p_Micro_2);
pause

%% =========================================================
%  Q5 — Frequency-Domain Analysis
% ==========================================================
L = length(Music_parfait);
f = Fs * (0:floor(L/2)) / L;
get_spectre = @(x) 2 * abs(x(1:floor(L/2)+1) / L);

Spectre_Music = get_spectre(fft(Music_parfait));
Spectre_M1    = get_spectre(fft(Micro_1));
Spectre_M2    = get_spectre(fft(Micro_2));

figure(2);
subplot(3,1,1);
plot(f, Spectre_Music);
title('Spectre : Musique (Référence)'); grid on;
xlabel('Fréquence (Hz)'); ylabel('Amplitude');

subplot(3,1,2);
plot(f, Spectre_M1);
title('Spectre : Micro 1 (Mélange)'); grid on;
xlabel('Fréquence (Hz)'); ylabel('Amplitude');

subplot(3,1,3);
plot(f, Spectre_M2);
title('Spectre : Micro 2 (Bruit)'); grid on;
xlabel('Fréquence (Hz)'); ylabel('Amplitude');

%% Q5.4 — High-Pass Butterworth Filter
fc = 1000;
[b, a] = butter(4, fc/(Fs/2), 'high');
Micro_1_FilreNum = filter(b, a, Micro_1);

figure(3);
clf; hold on;
plot(t, Music_parfait,    'b', 'LineWidth', 1.5);
plot(t, Micro_1_FilreNum, 'r', 'LineWidth', 1);
hold off; grid on;
xlabel('Temps (s)'); ylabel('Amplitude');
title('Comparaison Temporelle : Musique parfait vs Signal Filtré');
legend('Music\_parfait (Référence)', 'Micro\_1\_FilreNum (Résultat)', 'Location', 'best');

disp('==> Son Micro_1 filtré')
p_filtre = audioplayer(Micro_1_FilreNum, Fs);
playblocking(p_filtre);

%% =========================================================
%  Q6 — Simple Subtraction
% ==========================================================
Son_Sous = Micro_1 - Micro_2;

figure(4);
clf; hold on;
plot(t, Micro_1,      'g');
plot(t, Son_Sous,     'r');
plot(t, Music_parfait,'b', 'LineWidth', 1.5);
hold off; grid on;
title('Évaluation de la Soustraction des signaux (Domaine Temporel)');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Son\_Sous', 'Music\_parfait', 'Location', 'best');

Spectre_Sous = get_spectre(fft(Son_Sous));
figure(5);
clf; hold on;
plot(f, Spectre_Sous,  'b', 'LineWidth', 1);
plot(f, Spectre_Music, 'r', 'LineWidth', 1.2);
hold off; grid on;
xlabel('Fréquence (Hz)'); ylabel('Amplitude');
title('Analyse Spectrale : Efficacité de la Soustraction des signaux');
legend('Son\_Sous', 'Music\_parfait');

%% =========================================================
%  Q6 (LMS) — Adaptive Filtering with LMS Algorithm
% ==========================================================

%% --- Phase A: Learning ---
Nw = 3;                     % Filter order
mu = 0.01;                  % Convergence step
w  = zeros(Nw, 1);          % Initial weights
W_history   = zeros(Nw, N);
Music_lms_1 = zeros(N, 1);
err_lms     = zeros(N, 1);

for n = Nw : N
    x_vec = Micro_2(n : -1 : n - Nw + 1);
    y     = w' * x_vec;
    Music_lms_1(n) = Micro_1(n) - y;               % Cleaned signal
    w = w + mu * Music_lms_1(n) * x_vec;            % Weight update
    err_lms(n) = Music_lms_1(n) - Music_parfait(n); % Performance error
    W_history(:, n) = w;
end

figure(6);
clf;
plot(1:length(err_lms), err_lms.^2, 'b');
grid on;
title('Courbe d''apprentissage LMS : Erreur Quadratique Instantanée');
xlabel('Itérations (n)'); ylabel('Erreur Quadratique');
xlim([0 length(err_lms)]);

figure(7);
clf;
plot((0:N-1)/Fs, W_history', 'LineWidth', 1.5);
grid on;
title('Coefficients du filtre LMS');
xlabel('Temps (s)'); ylabel('Amplitude des Coefficients');
legend('w_1(n)', 'w_2(n)', 'w_3(n)', 'Location', 'best');

figure(8);
clf; hold on;
plot(t, Micro_1,      'g');
plot(t, Music_lms_1,  'r', 'LineWidth', 1);
plot(t, Music_parfait,'b', 'LineWidth', 1.5);
hold off; grid on;
title('Résultat Final LMS : Micro 1 vs Music\_lms\_1 vs Music\_parfait');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Music\_lms\_1', 'Music\_parfait', 'Location', 'best');

%% --- Phase B: Estimation (fixed coefficients) ---
w_final     = w;
Music_lms_2 = zeros(N, 1);

for n = Nw : N
    x_vec = Micro_2(n : -1 : n - Nw + 1);
    y_est = w_final' * x_vec;
    Music_lms_2(n) = Micro_1(n) - y_est;
end

figure(9);
clf; hold on;
plot(t, Micro_1,      'g');
plot(t, Music_lms_2,  'r', 'LineWidth', 1);
plot(t, Music_parfait,'b', 'LineWidth', 1.5);
hold off; grid on;
title('Résultat Estimation : Micro 1 vs Music\_lms\_2 vs Music\_parfait');
xlabel('Temps (s)'); ylabel('Amplitude');
legend('Micro 1', 'Music\_lms\_2', 'Music\_parfait', 'Location', 'best');

%% =========================================================
%  Q7 — Relative Error Comparison
% ==========================================================
Energie_Ref    = sum(Music_parfait.^2);
calc_err       = @(s) sum((s - Music_parfait).^2) / Energie_Ref;

Err_1_Original  = calc_err(Micro_1);
Err_2_Sous      = calc_err(Son_Sous);
Err_3_Classique = calc_err(Micro_1_FilreNum);
Err_4_LMS_Learn = calc_err(Music_lms_1);
Err_5_LMS_Fixed = calc_err(Music_lms_2);

fprintf('\n===== Relative Error Summary =====\n');
fprintf('1. Raw Signal  (Micro_1)        : %8.4f  (%.1f%%)\n', Err_1_Original,  Err_1_Original*100);
fprintf('2. Subtraction (Son_Sous)       : %8.4f  (%.1f%%)\n', Err_2_Sous,      Err_2_Sous*100);
fprintf('3. High-Pass Filter             : %8.4f  (%.1f%%)\n', Err_3_Classique, Err_3_Classique*100);
fprintf('4. LMS — Learning Phase         : %8.4f  (%.1f%%)\n', Err_4_LMS_Learn, Err_4_LMS_Learn*100);
fprintf('5. LMS — Estimation Phase       : %8.4f  (%.1f%%)\n', Err_5_LMS_Fixed, Err_5_LMS_Fixed*100);
fprintf('==================================\n');
