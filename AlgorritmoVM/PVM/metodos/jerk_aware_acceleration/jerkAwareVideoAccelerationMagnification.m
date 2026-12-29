function info = jerkAwareVideoAccelerationMagnification( ...
    inputFile, outputFile, alpha, targetHz, samplingRate, beta, varargin)
%JERKAWAREVIDEOACCELERATIONMAGNIFICATION Jerk-aware phase acceleration EVM.
% Implements Eqs. (1)-(7), (12)-(15) of the supplied paper for phase motion.
    p = inputParser;
    addParameter(p, 'PyramidType', 'halfOctave', ...
        @(x) ischar(x) || isstring(x));
    addParameter(p, 'Scale', 1, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0 && x <= 1);
    addParameter(p, 'PropagationLevels', 5, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x >= 0);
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
    validateattributes(beta, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    if targetHz >= samplingRate/2
        error('JAF:Nyquist', 'targetHz must be below the Nyquist frequency.');
    end

    progressFcn = p.Results.ProgressFcn;
    report(progressFcn, 0, 'Leyendo video y creando piramide');
    state = vmmReadVideoFFT(inputFile, samplingRate, p.Results.Scale, ...
        @(fraction, message) report(progressFcn, 0.05*fraction, message), etapa);
    etapa('Descomposicion');
    pyramid = vmmCreatePhasePyramid(state.processSize, ...
        char(p.Results.PyramidType));
    levels = pyramid.levels;
    jerkWeights = cell(size(levels));
    groupCount = ceil(numel(levels)/pyramid.orientations);

    for levelIndex = 1:numel(levels)
        level = levels(levelIndex);
        phase = vmmGetPhaseLevel(state, pyramid, level, etapa);
        [~, weight] = vmmJerkAwareWeight(phase, samplingRate, targetHz, beta, etapa);
        scaleGroup = floor((level-2)/pyramid.orientations)+1;
        scaleDown = 2^(-(scaleGroup-1)/pyramid.scalesPerOctave);
        jerkWeights{levelIndex} = min(1, max(0, weight.^(1/scaleDown)));
        etapa('Otros');
        report(progressFcn, 0.05+0.35*levelIndex/numel(levels), ...
            sprintf('Calculando jerk: subbanda %d de %d', ...
            levelIndex, numel(levels)));
    end

    outputSpectrum = complex(zeros(size(state.spectrum), 'single'));
    for levelIndex = 1:numel(levels)
        level = levels(levelIndex);
        phase = vmmGetPhaseLevel(state, pyramid, level, etapa);
        [acceleration, ~] = vmmJerkAwareWeight( ...
            phase, samplingRate, targetHz, beta, etapa);
        correctionWeight = jerkWeights{levelIndex};
        scaleGroup = floor((level-2)/pyramid.orientations)+1;
        for coarseGroup = scaleGroup+1:min( ...
                groupCount, scaleGroup+p.Results.PropagationLevels)
            coarseLevel = 2+(coarseGroup-1)*pyramid.orientations+mod(level-2,pyramid.orientations);
            coarseIndex = find(levels == coarseLevel, 1);
            if isempty(coarseIndex)
                continue;
            end
            coarseWeight = resizeWeightStack( ...
                jerkWeights{coarseIndex}, ...
                [size(correctionWeight, 1), size(correctionWeight, 2)]);
            correctionWeight = correctionWeight .* coarseWeight;
        end
        etapa('Amplificacion');
        correction = alpha .* acceleration .* correctionWeight;
        etapa('Amplificacion');
        outputSpectrum = vmmAccumulatePhaseLevel(state, pyramid, level, ...
            correction, outputSpectrum, etapa);
        etapa('Otros');
        report(progressFcn, 0.40+0.40*levelIndex/numel(levels), ...
            sprintf('Amplificando: subbanda %d de %d', ...
            levelIndex, numel(levels)));
    end
    etapa('Reconstruccion');
    outputSpectrum = vmmAddResidualBands(state, pyramid, outputSpectrum);
    vmmWriteMagnifiedVideo(state, outputSpectrum, outputFile, ...
        @(fraction, message) report(progressFcn, ...
        0.80+0.20*fraction, message), etapa);
    info = struct('outputFile', outputFile, 'frames', state.frameCount, ...
        'frameRate', state.frameRate, 'samplingRate', samplingRate, ...
        'targetHz', targetHz, 'alpha', alpha, 'beta', beta, ...
        'pyramidType', pyramid.pyramidType);
end

function resized = resizeWeightStack(weight, outputSize)
    resized = zeros(outputSize(1), outputSize(2), size(weight, 3), 'single');
    for frameIndex = 1:size(weight, 3)
        resized(:, :, frameIndex) = imresize( ...
            weight(:, :, frameIndex), outputSize, 'bicubic');
    end
    resized = min(1, max(0, resized));
end

function report(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(min(1, max(0, fraction)), message);
    end
end
