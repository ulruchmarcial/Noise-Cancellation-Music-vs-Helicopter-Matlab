# Noise Cancellation: Music vs Helicopter 🎵🚁

> **GEI-1055 — Signaux et systèmes linéaires | UQTR, Automne 2025**

Adaptive interference cancellation system that isolates music from helicopter engine noise using the **LMS (Least Mean Squares)** algorithm — implemented from scratch in MATLAB.

---

## Table of Contents

- [Problem Statement](#problem-statement)
- [Signal Description](#signal-description)
- [Methods Compared](#methods-compared)
- [LMS Algorithm](#lms-algorithm)
- [Results](#results)
- [Repository Structure](#repository-structure)
- [How to Run](#how-to-run)
- [Authors](#authors)

---

## Problem Statement

Imagine recording music inside a helicopter: the microphone captures both the music and the engine roar. A second microphone placed near the engine captures the noise alone. The goal is to **reconstruct the clean music signal** from these two recordings.

This is a classic **adaptive noise cancellation** problem where classical fixed filters fail because the noise and music spectra overlap completely.

```
Micro_1  =  Music  +  Helicopter_noise   (inside helicopter)
Micro_2  =  Helicopter_noise             (near motor)
Goal     →  recover  Music_parfait
```

---

## Signal Description

| Signal | Description |
|--------|-------------|
| `Music_parfait` | Clean reference music (ground truth) |
| `Micro_1` | Music + helicopter noise — recorded inside the helicopter |
| `Micro_2` | Helicopter noise only — recorded near the motor |
| `Fs` | Sampling frequency |

---

## Methods Compared

Five approaches are implemented and compared against the clean reference:

### Method 1 — Raw Signal (baseline)
No processing. `Micro_1` as-is.

### Method 2 — Simple Subtraction
```
Son_Sous = Micro_1 - Micro_2
```
Direct subtraction of the noise microphone. Fails because the noise transfer function between the two microphones is unknown.

### Method 3 — Classical Digital Filter (High-Pass Butterworth)
```matlab
fc = 1000; % Hz
[b,a] = butter(4, fc/(Fs/2), 'high');
Micro_1_FilreNum = filter(b, a, Micro_1);
```
Applies a 4th-order high-pass Butterworth filter at 1 kHz to attenuate low-frequency engine noise.  
**Limitation:** the noise spectrum overlaps with the music — spectral separation is impossible.

### Method 4 — LMS Adaptive Filter (Learning Phase)
The LMS algorithm adapts filter weights in real-time to estimate the noise component of `Micro_1`, using `Micro_2` as the noise reference.

### Method 5 — LMS Adaptive Filter (Estimation Phase)
After learning converges, the final fixed weights are used for a clean pass estimation — no further weight updates.

---

## LMS Algorithm

The **Least Mean Squares (LMS)** algorithm is an iterative adaptive filter that minimizes the mean squared error between the filter output and the desired signal.

### Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| `Nw` | 3 | Filter order (number of coefficients) |
| `mu` | 0.01 | Convergence step size |
| Initial weights | `[0, 0, 0]` | Zero initialization |

### Update Equations

$$\hat{y}(n) = \mathbf{w}^T(n) \cdot \mathbf{x}(n)$$

$$e(n) = \text{Micro}_1(n) - \hat{y}(n) \quad \text{(cleaned signal)}$$

$$\mathbf{w}(n+1) = \mathbf{w}(n) + \mu \cdot e(n) \cdot \mathbf{x}(n)$$

Where:
- $\mathbf{x}(n) = [\text{Micro}_2(n), \text{Micro}_2(n-1), \text{Micro}_2(n-2)]^T$ — noise reference vector
- $\hat{y}(n)$ — estimated noise
- $e(n)$ — cleaned output (approximation of `Music_parfait`)
- $\mathbf{w}$ — adaptive filter weights

> **Key insight:** Unlike standard LMS where the error tends to 0, here the error converges to `Music_parfait` — because the "residual" after removing the noise estimate IS the music signal.

### Learning Phase (Phase A)
Weights update at every sample. The filter progressively learns the noise transfer function between `Micro_2` and `Micro_1`.

### Estimation Phase (Phase B)
Weights are frozen at their final learned values (`w_final`). A clean pass is performed — no adaptation, just filtering.

---

## Results

### Figures

#### Figure 1 — Time-Domain Signals
![Time domain signals](figures/fig1_time_domain_signals.png)

> Three signals shown over 1.5 s: clean music (blue), contaminated microphone inside the helicopter (red), and noise reference near the motor (black).

---

#### Figure 2 — Frequency Spectra
![Frequency spectra](figures/fig2_frequency_spectra.png)

> The spectra of the helicopter noise and music **completely overlap** across the entire frequency range — this is why classical filters fail.

---

#### Figure 3 — High-Pass Butterworth Filter (4th order, 1 kHz)
![High-pass filter result](figures/fig3_highpass_filter_result.png)

> Even after cutting frequencies below 1 kHz, the filtered signal (red) still diverges significantly from the clean music (blue) due to spectral overlap.

---

#### Figure 4 — Simple Subtraction (Time Domain)
![Subtraction time domain](figures/fig4_subtraction_time.png)

> `Son_Sous = Micro_1 − Micro_2`. The result (red) does not match the music (blue) because the noise transfer function between the two microphones is unknown.

---

#### Figure 5 — Simple Subtraction (Frequency Domain)
![Subtraction spectrum](figures/fig5_subtraction_spectrum.png)

> Spectral comparison shows the subtraction result still differs significantly from the reference music.

---

#### Figure 6 — LMS Learning Curve (Squared Error)
![LMS learning curve](figures/fig6_lms_learning_curve.png)

> The instantaneous squared error decreases as the LMS filter adapts its weights, converging toward the clean music signal.

---

#### Figure 7 — LMS Coefficient Evolution
![LMS coefficients](figures/fig7_lms_coefficients.png)

> The three filter weights (`w₁`, `w₂`, `w₃`) stabilize after approximately **1.5 seconds**, indicating the filter has converged and learned the noise transfer path.

---

#### Figure 8 — LMS Learning Phase Result
![LMS learning result](figures/fig8_lms_learning_result.png)

> During learning, `Music_lms_1` (red) progressively aligns with `Music_parfait` (blue), separating from the noisy `Micro_1` (green).

---

#### Figure 9 — LMS Estimation Phase Result
![LMS estimation result](figures/fig9_lms_estimation_result.png)

> Using the final frozen weights, `Music_lms_2` (red) shows the best reconstruction of the clean music signal — the closest match to `Music_parfait` (blue).

---

#### Figure 10 — Error Comparison (All 5 Methods)
![Error comparison](figures/fig10_error_comparison.png)

---

### Relative Error Comparison

$$\varepsilon = \frac{\sum_{n}(s(n) - \text{Music\_parfait}(n))^2}{\sum_{n}\text{Music\_parfait}(n)^2}$$

| Method | Relative Error | Percentage |
|--------|---------------|------------|
| Raw signal (Micro_1) | 53.1581 | **5315.8%** |
| Simple subtraction | 2.2670 | 226.7% |
| High-pass filter | 2.4094 | 240.9% |
| LMS — Learning phase | 1.8429 | 184.3% |
| **LMS — Estimation phase** | **1.3348** | **133.5%** |

### Key Observations

- **Classical filtering fails** because the helicopter and music spectra completely overlap — any frequency-based separation destroys part of the music.
- **Simple subtraction** reduces the error from 5315% to 226% but introduces artifacts — the noise transfer function between the two microphones is not accounted for.
- **LMS adaptive filtering** is the only approach that models the actual noise transfer path, yielding a **40× reduction** in relative error compared to the raw signal.
- The **estimation phase outperforms the learning phase** because it uses the fully converged, stable weights — avoiding the transient noise introduced during early learning iterations.
- Weight convergence is visible in Figure 7: all three coefficients stabilize after ~1.5 seconds.

---

## Repository Structure

```
noise-cancellation-helicopter-music/
├── README.md
├── src/
│   ├── noise_canceller_lms.m     # Full MATLAB implementation (interactive)
│   └── export_figures.m          # Exports all 10 figures to figures/
├── data/
│   └── GEI1055_Data_misession_2025.mat   # Signal data (not tracked by git)
├── docs/
│   └── ProjetMiSession_GEI_1055_NoiseCanceller_2025_VF.pdf   # Full report
└── figures/
    └── fig1_time_domain_signals.png … fig10_error_comparison.png
```

> **Note:** The `.mat` data file is not tracked by Git (see `.gitignore`). Place it in the `data/` folder before running the script.

---

## How to Run

### Requirements
- MATLAB R2021a or later
- Signal Processing Toolbox

### Steps

1. Clone this repository:
   ```bash
   git clone https://github.com/<your-username>/noise-cancellation-helicopter-music.git
   cd noise-cancellation-helicopter-music
   ```

2. Place `GEI1055_Data_misession_2025.mat` in the `data/` folder.

3. Open MATLAB and run:
   ```matlab
   cd src
   noise_canceller_lms
   ```

4. The script will generate **9 interactive figures** and print the relative error summary to the console. Run `export_figures.m` to export all **10 figures** (including the error comparison bar chart) to the `figures/` folder.

### Expected Console Output
```
===== Relative Error Summary =====
1. Raw Signal  (Micro_1)        :  53.1581  (5315.8%)
2. Subtraction (Son_Sous)       :   2.2670  (226.7%)
3. High-Pass Filter             :   2.4094  (240.9%)
4. LMS — Learning Phase         :   1.8429  (184.3%)
5. LMS — Estimation Phase       :   1.3348  (133.5%)
==================================
```

---

## Theoretical Background

### Why Classical Filters Fail
The noise spectrum of the helicopter engine overlaps with the music spectrum across the entire frequency range. Any low-pass or high-pass filter that suppresses noise also removes music components, making spectral separation fundamentally impossible.

### LMS vs RLS

| Feature | LMS | RLS |
|---------|-----|-----|
| Complexity | Low — O(N) per step | High — O(N²) per step |
| Convergence speed | Slow | Fast |
| Sensitivity to step size | High | Low |
| Implementation | Simple | Complex |

LMS was chosen for this project due to its simplicity and sufficient convergence for the given signal length.

---

## Authors

| Name | Student |
|------|---------|
| Ngomen Ulruch Marcial | UQTR — GEI |
| Nya Yatat Frank Armand | UQTR — GEI |

**Course:** GEI-1055 Signaux et systèmes linéaires  
**Institution:** Université du Québec à Trois-Rivières (UQTR)  
**Semester:** Automne 2025  
