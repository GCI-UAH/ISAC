% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the European Union Public Licence (EUPL), version 1.2.
% SPDX-License-Identifier: EUPL-1.2

function sPilots = GetZcSeq(NumUe, N_FFT, CFO)
%GETZCSEQ Generate shifted Zadoff-Chu pilot sequences with optional CFO.
%
%   sPilots = GETZCSEQ(NumUe, N_FFT, CFO) generates one pilot sequence
%   per user. The first N_FFT-1 samples are generated using
%   zadoffChuSeq(1, N_FFT-1); the final sample is initialized to one.
%   Subsequent user sequences are obtained by circularly shifting the
%   first sequence by -iue*293 samples, following the original method.
%
%   CFO contains one normalized CFO value per user. A CFO is applied only
%   when 0 < CFO(iue) <= 0.5, as in the original implementation.
%
%   Output
%     sPilots.Seq  N_FFT-by-NumUe matrix of complex pilot sequences.
%
%   Requirement
%     MATLAB function zadoffChuSeq (5G Toolbox).
%
%   The fixed cyclic-shift spacing (293) and the N_FFT-1 construction are
%   retained from the source implementation. They are not generalized
%   or optimized by this function.

    % Validate the input dimensions.
    validateattributes(NumUe, {'numeric'}, ...
        {'scalar', 'integer', 'positive', 'finite'});
    validateattributes(N_FFT, {'numeric'}, ...
        {'scalar', 'integer', '>=', 2, 'finite'});

    if nargin < 3 || isempty(CFO)
        CFO = zeros(NumUe, 1);
    end

    validateattributes(CFO, {'numeric'}, ...
        {'vector', 'numel', NumUe, 'real', 'finite'});

    % Generate the base Zadoff-Chu sequence.
    Seq = ones(N_FFT, NumUe);
    Seq(1:end-1, 1) = zadoffChuSeq(1, N_FFT-1);

    % Generate the sequences for the remaining users using cyclic shifts.
    for iue = 2:NumUe
        Seq(:, iue) = circshift(Seq(:, 1), -iue*293);
    end

    % Apply the normalized carrier-frequency offset when requested.
    Time = (0:(N_FFT-1)).';
    for iue = 1:NumUe
        cfo = CFO(iue);
        if cfo > 0 && cfo <= 0.5
            warning('GetZcSeq:CFOEnabled', ...
                'CFO activated for UE %d.', iue);
            vcfo = exp(1i * 2*pi * Time * cfo / N_FFT);
            Seq(:, iue) = Seq(:, iue) .* vcfo;
        end
    end

    % Return the generated pilot sequences.
    sPilots.Seq = Seq;
end
