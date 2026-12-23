% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the European Union Public Licence (EUPL), version 1.2.
% SPDX-License-Identifier: EUPL-1.2

function power = GetMeanPower(complex_symbols)
%GETMEANPOWER Compute the mean squared magnitude of complex samples.
%
%   POWER = GETMEANPOWER(COMPLEX_SYMBOLS) returns the mean of
%   abs(COMPLEX_SYMBOLS).^2. For a matrix, MATLAB computes the mean
%   along the first non-singleton dimension, matching the original helper.

    power = mean(abs(complex_symbols).^2);
end
