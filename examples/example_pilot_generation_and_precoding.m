% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the European Union Public Licence (EUPL), version 1.2.
% SPDX-License-Identifier: EUPL-1.2

%% Example: Zadoff-Chu pilot generation and artificial precoding
% This script demonstrates the three precoding variants implemented in
% SecRefSig: classical multipath, random phase-only, and tap-based phase-only.
% The random components are repeatable because the random seed is fixed.

clear;
clc;
close all;

% Add the source folder to the MATLAB path.
projectRoot = fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(projectRoot, 'src'));

% Set reproducible simulation parameters.
rng(1, 'twister');
N_FFT = 2048;
N_UE = 2;
CFO = zeros(N_UE, 1);

% Generate the Zadoff-Chu pilot sequences.
sPilots = GetZcSeq(N_UE, N_FFT, CFO);
zcPilot = sPilots.Seq(:, 1);

% Generate the classical artificial multipath precoding variant.
oClassical = SecRefSig(N_FFT, 1);
oClassical = oClassical.GenArtMult(8);
pilotClassical = oClassical.AmEnc(zcPilot, 1, 'Classical');

% Generate the random phase-only precoding variant.
oRandomCe = SecRefSig(N_FFT, 1);
oRandomCe = oRandomCe.GenArtMultCe(pi/4);
pilotRandomCe = oRandomCe.AmEnc(zcPilot, 1, 'Constant');

% Generate the tap-based phase-only precoding variant.
oTapCe = SecRefSig(N_FFT, 1);
oTapCe = oTapCe.GenArtMultCeTaps(8, 2);
pilotTapCe = oTapCe.AmEnc(zcPilot, 1, 'Constant');

% Verify that the tap-based phase-only precoder has unit magnitude.
precoderMagnitude = abs(oTapCe.AM_RanExpCe);
fprintf('Tap-based CE precoder magnitude range: [%.6f, %.6f]\n', ...
    min(precoderMagnitude), max(precoderMagnitude));

% Compare the magnitude of the pilot spectra.
figure;
plot(20*log10(abs(fft(zcPilot)) + eps), 'LineWidth', 1.2);
hold on;
plot(20*log10(abs(fft(pilotClassical)) + eps), 'LineWidth', 1.2);
plot(20*log10(abs(fft(pilotRandomCe)) + eps), 'LineWidth', 1.2);
plot(20*log10(abs(fft(pilotTapCe)) + eps), 'LineWidth', 1.2);
hold off;
grid on;
xlabel('Subcarrier index');
ylabel('Magnitude (dB)');
legend('Original ZC', 'Classical multipath', ...
    'Random phase-only', 'Tap-based phase-only', ...
    'Location', 'best');
title('Frequency-domain pilot magnitude');

% Compare the precoding phase profiles.
figure;
plot(unwrap(angle(oClassical.AM_RanExp)), 'LineWidth', 1.2);
hold on;
plot(unwrap(angle(oRandomCe.AM_RanExpCe)), 'LineWidth', 1.2);
plot(unwrap(angle(oTapCe.AM_RanExpCe)), 'LineWidth', 1.2);
hold off;
grid on;
xlabel('Subcarrier index');
ylabel('Unwrapped phase (rad)');
legend('Classical multipath', 'Random phase-only', ...
    'Tap-based phase-only', 'Location', 'best');
title('Artificial precoding phase');

% Demonstrate inverse precoding for the tap-based CE variant.
pilotRecovered = oTapCe.AmDec(pilotTapCe, 1, 'Constant');
recoveryError = norm(pilotRecovered - zcPilot) / norm(zcPilot);
fprintf('Relative reconstruction error: %.3e\n', recoveryError);
