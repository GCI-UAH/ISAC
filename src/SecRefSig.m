% Copyright (c) 2026 Kun Chen-Hu
% Licensed under the European Union Public Licence (EUPL), version 1.2.
% SPDX-License-Identifier: EUPL-1.2

classdef SecRefSig
%SECREFSIG Artificial multipath phase precoding for reference signals.
%
%   The class generates frequency-domain artificial precoding responses
%   and applies/removes them to/from reference signals.
%
%   Supported precoding types
%     'Classical'  Complex-valued artificial multipath response.
%     'Constant'   Unit-modulus, phase-only precoding response.
%
%   Main methods
%     GenArtMult       Random complex multipath response.
%     GenArtMultCe     Random phase-only response.
%     GenArtMultCeTaps Phase-only response obtained from a weighted sum
%                      of frequency-domain delay ramps.
%     AmEnc            Apply the selected precoding response.
%     AmDec            Apply its inverse.
%
%   The method GenArtMultCeTaps retains the phase-extraction operation
%       P[k] = exp(1j*angle(sum_l a_l exp(-1j*2*pi*k*d_l/N_FFT))).
%   Thus, the resulting precoding coefficients have unit magnitude.

    properties
        % Number of FFT points.
        N_FFT = 0;

        % Number of users represented by the precoding matrices.
        N_UE = 0;

        % Reserved property retained from the original class.
        Virtual_Chan = [];

        % Classical artificial multipath response and inverse.
        AM_RanExp = [];
        AM_RanExpInv = [];

        % Constant-envelope (phase-only) response and inverse.
        AM_RanExpCe = [];
        AM_RanExpInvCe = [];
    end

    methods
        function obj = SecRefSig(N_FFT, N_UE)
            %SECREFSIG Construct the precoding object.
            validateattributes(N_FFT, {'numeric'}, ...
                {'scalar', 'integer', '>=', 2, 'finite'});
            validateattributes(N_UE, {'numeric'}, ...
                {'scalar', 'integer', 'positive', 'finite'});

            obj.N_FFT = N_FFT;
            obj.N_UE = N_UE;
        end

        function obj = GenArtMult(obj, NumTaps)
            %GENARTMULT Generate a normalized random multipath response.
            validateattributes(NumTaps, {'numeric'}, ...
                {'scalar', 'integer', 'positive', 'finite'});

            % Generate a complex Gaussian channel impulse response.
            raychan = sqrt(1/2) .* ...
                (randn(NumTaps, 1) + 1i*randn(NumTaps, 1));

            % Normalize the mean power and transform it to frequency.
            pow = GetMeanPower(raychan);
            raychan = raychan / sqrt(pow);
            obj.AM_RanExp = fft(raychan, obj.N_FFT, 1) / sqrt(NumTaps);

            % Store the inverse response.
            obj.AM_RanExpInv = 1 ./ obj.AM_RanExp;
        end

        function obj = GenArtMultCe(obj, MaxPhase)
            %GENARTMULTCE Generate random unit-modulus phase coefficients.
            validateattributes(MaxPhase, {'numeric'}, ...
                {'scalar', 'real', 'nonnegative', 'finite'});
            if MaxPhase > pi
                error('SecRefSig:InvalidMaxPhase', ...
                    'The maximum phase must not exceed pi.');
            end

            % Generate independent random phases for each subcarrier/user.
            rand_phase = MaxPhase * (2*rand(obj.N_FFT, obj.N_UE) - 1);
            obj.AM_RanExpCe = exp(1i * rand_phase);
            obj.AM_RanExpInvCe = conj(obj.AM_RanExpCe);
        end

        function obj = GenArtMultCeTaps(obj, NumTaps, Offset)
            %GENARTMULTCETAPS Generate phase-only multipath precoding.
            %
            %   NUMTAPS supports 1, 2, 4, or 8. OFFSET shifts all selected
            %   delay indices. The tap delays and weights reproduce the
            %   original implementation.

            validateattributes(NumTaps, {'numeric'}, ...
                {'scalar', 'integer', 'positive', 'finite'});
            validateattributes(Offset, {'numeric'}, ...
                {'scalar', 'integer', 'finite'});

            % Select the supported delay profiles and tap weights.
            switch NumTaps
                case 1
                    delays = 1;
                    weights = 1.0;
                case 2
                    delays = [1, 2];
                    weights = [0.8, 0.5];
                case 4
                    delays = [1, 2, 4, 5];
                    weights = [0.8, 0.5, 0.35, 0.2];
                case 8
                    delays = [1, 2, 4, 5, 7, 8, 10, 11];
                    weights = [0.8, 0.5, 0.35, 0.2, ...
                               0.15, 0.1, 0.08, 0.05];
                otherwise
                    error('SecRefSig:UnsupportedNumTaps', ...
                        'Supported tap counts are 1, 2, 4, and 8.');
            end

            % Apply the delay offset.
            delays = delays + Offset - 1;

            % Build the weighted sum of frequency-domain delay ramps.
            mask_linear = zeros(obj.N_FFT, 1);
            k = (0:obj.N_FFT-1).';
            for itap = 1:length(delays)
                mask_linear = mask_linear + weights(itap) .* ...
                    exp(-1i * 2*pi * k * delays(itap) / obj.N_FFT);
            end

            % Extract phase only to obtain unit-modulus coefficients.
            obj.AM_RanExpCe = exp(1i * angle(mask_linear));
            obj.AM_RanExpInvCe = conj(obj.AM_RanExpCe);
        end

        function DataMatOut = AmEnc(obj, DataMatIn, SelUe, Type)
            %AMENC Apply artificial precoding to an input reference signal.
            validateattributes(SelUe, {'numeric'}, ...
                {'scalar', 'integer', '>=', 1, '<=', obj.N_UE});
            if size(DataMatIn, 1) ~= obj.N_FFT
                warning('SecRefSig:InputLength', ...
                    'The first input dimension differs from N_FFT.');
            end

            % Transform the input signal to the frequency domain.
            pil_freq = fft(DataMatIn, obj.N_FFT, 1);

            % Apply the selected frequency-domain precoding response.
            switch Type
                case 'Classical'
                    obj.checkInitialized(obj.AM_RanExp, 'GenArtMult');
                    pil_enc = obj.AM_RanExp(:, SelUe) .* pil_freq;
                case 'Constant'
                    obj.checkInitialized(obj.AM_RanExpCe, ...
                        'GenArtMultCe or GenArtMultCeTaps');
                    pil_enc = obj.AM_RanExpCe(:, SelUe) .* pil_freq;
                otherwise
                    error('SecRefSig:InvalidType', ...
                        'Type must be ''Classical'' or ''Constant''.');
            end

            % Transform the precoded signal back to the time domain.
            DataMatOut = ifft(pil_enc, obj.N_FFT, 1);
        end

        function DataMatOut = AmDec(obj, DataMatIn, SelUe, Type)
            %AMDEC Remove the selected artificial precoding response.
            validateattributes(SelUe, {'numeric'}, ...
                {'scalar', 'integer', '>=', 1, '<=', obj.N_UE});
            if size(DataMatIn, 1) ~= obj.N_FFT
                warning('SecRefSig:InputLength', ...
                    'The first input dimension differs from N_FFT.');
            end

            % Transform the input signal to the frequency domain.
            pil_freq = fft(DataMatIn, obj.N_FFT, 1);

            % Apply the inverse frequency-domain precoding response.
            switch Type
                case 'Classical'
                    obj.checkInitialized(obj.AM_RanExpInv, 'GenArtMult');
                    pil_enc = obj.AM_RanExpInv(:, SelUe) .* pil_freq;
                case 'Constant'
                    obj.checkInitialized(obj.AM_RanExpInvCe, ...
                        'GenArtMultCe or GenArtMultCeTaps');
                    pil_enc = obj.AM_RanExpInvCe(:, SelUe) .* pil_freq;
                otherwise
                    error('SecRefSig:InvalidType', ...
                        'Type must be ''Classical'' or ''Constant''.');
            end

            % Transform the result back to the time domain.
            DataMatOut = ifft(pil_enc, obj.N_FFT, 1);
        end
    end

    methods (Access = private)
        function checkInitialized(~, response, generatorName)
            %CHECKINITIALIZED Ensure that the required response exists.
            if isempty(response)
                error('SecRefSig:UninitializedResponse', ...
                    'Call %s before encoding or decoding.', generatorName);
            end
        end
    end
end
