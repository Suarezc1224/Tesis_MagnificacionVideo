function info = bilateralVideoMagnification( ...
    inputFile, outputFile, alpha, targetHz, samplingRate, epsilonPixels, varargin)
%BILATERALVIDEOMAGNIFICATION Bilateral Video Magnification Filter (BVMF).
% Uses a phase-based complex steerable pyramid and the paper's temporally
% varying LoG/Gaussian kernel. epsilonPixels is the motion-magnitude cutoff.
    p = inputParser;
    addParameter(p, 'PyramidType', 'halfOctave', ...
        @(x) ischar(x) || isstring(x));
    addParameter(p, 'Scale', 1, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0 && x <= 1);
    addParameter(p, 'ProgressFcn', [], ...
        @(x) isempty(x) || isa(x, 'function_handle'));
    addParameter(p,'Etapa',@(~) [],@(f) isa(f,'function_handle'));
    parse(p, varargin{:});
    etapa = p.Results.Etapa;
    validateattributes(alpha, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'nonnegative'});
    validateattributes(targetHz, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(samplingRate, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(epsilonPixels, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    if targetHz >= samplingRate/2
        error('BVMF:Nyquist', 'targetHz must be below the Nyquist frequency.');
    end
    progressFcn = p.Results.ProgressFcn;
    report(progressFcn, 0, 'Leyendo video');
    state = vmmReadVideoFFT(inputFile, samplingRate, p.Results.Scale, ...
        @(fraction, message) report(progressFcn, 0.05*fraction, message), etapa);
    etapa('Descomposicion');
    pyramid = vmmCreatePhasePyramid(state.processSize, ...
        char(p.Results.PyramidType));
    outputSpectrum = complex(zeros(size(state.spectrum), 'single'));
    levelCount = numel(pyramid.levels);
    for levelIndex = 1:levelCount
        level = pyramid.levels(levelIndex);
        phase = vmmGetPhaseLevel(state, pyramid, level, etapa);
        etapa('Complemento');
        angularFrequency = vmmTargetFrequency( ...
            pyramid.croppedFilters{level}, ...
            pyramid.filterIndices(level, :), state.processSize);
        etapa('FiltradoTemporal');
        phaseBand = bilateralPhaseFilter(phase, samplingRate, targetHz, ...
            epsilonPixels, angularFrequency, etapa);
        etapa('Amplificacion');
        outputSpectrum = vmmAccumulatePhaseLevel(state, pyramid, level, ...
            alpha .* phaseBand, outputSpectrum, etapa);
        etapa('Otros');
        report(progressFcn, 0.05+0.75*levelIndex/levelCount, ...
            sprintf('BVMF: procesando subbanda %d de %d', levelIndex, levelCount));
    end
    etapa('Reconstruccion');
    outputSpectrum = vmmAddResidualBands(state, pyramid, outputSpectrum);
    vmmWriteMagnifiedVideo(state, outputSpectrum, outputFile, ...
        @(fraction, message) report(progressFcn, ...
        0.80+0.20*fraction, message), etapa);
    info = struct('outputFile', outputFile, 'frames', state.frameCount, ...
        'frameRate', state.frameRate, 'samplingRate', samplingRate, ...
        'targetHz', targetHz, 'alpha', alpha, ...
        'epsilonPixels', epsilonPixels, 'pyramidType', pyramid.pyramidType);
end

function filtered = bilateralPhaseFilter(signal, samplingRate, targetHz, ...
    epsilonPixels, angularFrequency, etapa)
% The input-intensity kernel uses the phase shift theorem: delta phase=nu*dx.
    radius = max(1, ceil(samplingRate/targetHz));
    offsets = -radius:radius;
    timeSeconds = offsets ./ samplingRate;
    sigma = sqrt(2)/(2*pi*targetHz);
    rawKernel = -((timeSeconds.^2-sigma^2)./sigma^4) .* ...
        exp(-(timeSeconds.^2)./(2*sigma^2));
    rawKernel = rawKernel-mean(rawKernel); % finite-window DC balance
    normalization = abs(sum(rawKernel .* ...
        exp(-1i*2*pi*targetHz*timeSeconds)));
    if normalization <= eps
        error('BVMF:DegenerateLoG', 'LoG normalization is numerically zero.');
    end
    temporalKernel = single(rawKernel ./ normalization);
    localWindow = 2*radius+1;
    localMean = vmmTemporalConvolution(signal, ...
        single(ones(1, localWindow)./localWindow));
    etapa('Complemento');
    localChange = signal-localMean;
    sigmaEpsilon = angularFrequency*epsilonPixels/sqrt(2*log(2));
    if sigmaEpsilon <= eps
        error('BVMF:DegenerateMagnitudeScale', ...
            'The selected subband gives an invalid epsilon scale.');
    end
    weights = exp(-(localChange.^2)./(2*sigmaEpsilon^2));
    etapa('FiltradoTemporal');
    filtered = zeros(size(signal), 'single');
    frameCount = size(signal, 3);
    for kernelIndex = 1:numel(offsets)
        sourceIndices = min(frameCount, max(1, ...
            (1:frameCount)+offsets(kernelIndex)));
        filtered = filtered + temporalKernel(kernelIndex) .* ...
            weights(:, :, sourceIndices) .* signal(:, :, sourceIndices);
    end
end

function report(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(min(1, max(0, fraction)), message);
    end
end
