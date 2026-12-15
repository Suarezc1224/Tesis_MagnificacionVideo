function info = handheldPhaseMagnification( ...
    inputFile, outputFile, alpha, lowHz, highHz, samplingRate, roi, varargin)
%HANDHELDPHASEMAGNIFICATION Phase magnification with handheld camera motion.
% Implements acceleration/jerk filtering followed by region-guided sparse
% phase reconstruction using a sinusoidal dictionary (RGOMP-style OMP).
    p = inputParser;
    addParameter(p, 'PyramidType', 'halfOctave', ...
        @(x) ischar(x) || isstring(x));
    addParameter(p, 'Scale', 1, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0 && x <= 1);
    addParameter(p, 'Beta', 1, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0);
    addParameter(p, 'BackgroundRetention', 0.1, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x >= 0 && x <= 1);
    addParameter(p, 'MaxAtoms', 3, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && ...
        x >= 1 && x == fix(x));
    addParameter(p, 'FrequencyStep', 0.01, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x > 0);
    addParameter(p, 'RelativeTolerance', 0.05, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x >= 0 && x < 1);
    addParameter(p, 'PropagationLevels', 5, ...
        @(x) isnumeric(x) && isscalar(x) && isfinite(x) && x >= 0);
    addParameter(p, 'ProgressFcn', [], ...
        @(x) isempty(x) || isa(x, 'function_handle'));
    parse(p, varargin{:});
    validateattributes(alpha, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'nonnegative'});
    validateattributes(lowHz, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(highHz, {'numeric'}, ...
        {'scalar', 'real', 'finite', '>', lowHz});
    validateattributes(samplingRate, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(roi, {'numeric'}, ...
        {'vector', 'numel', 4, 'real', 'finite', 'positive'});
    if highHz >= samplingRate/2
        error('PVMHC:Nyquist', 'highHz must be below the Nyquist frequency.');
    end
    progressFcn = p.Results.ProgressFcn;
    report(progressFcn, 0, 'Leyendo video y creando piramide');
    state = vmmReadVideoFFT(inputFile, samplingRate, p.Results.Scale, ...
        @(fraction, message) report(progressFcn, 0.05*fraction, message));
    pyramid = vmmCreatePhasePyramid(state.processSize, ...
        char(p.Results.PyramidType));
    levels = pyramid.levels;
    jerkWeights = cell(size(levels));
    groupCount = ceil(numel(levels)/pyramid.orientations);

    for levelIndex = 1:numel(levels)
        level = levels(levelIndex);
        phase = vmmGetPhaseLevel(state, pyramid, level);
        [~, weight] = vmmJerkAwareWeight( ...
            phase, samplingRate, (lowHz+highHz)/2, p.Results.Beta);
        scaleGroup = floor((level-2)/pyramid.orientations)+1;
        scaleDown = 2^(-(scaleGroup-1)/pyramid.scalesPerOctave);
        jerkWeights{levelIndex} = min(1, max(0, weight.^(1/scaleDown)));
        report(progressFcn, 0.05+0.25*levelIndex/numel(levels), ...
            sprintf('Separando movimiento: nivel %d de %d', ...
            levelIndex, numel(levels)));
    end

    time = (0:state.frameCount-1)' ./ samplingRate;
    frequencies = lowHz:p.Results.FrequencyStep:highHz;
    if numel(frequencies) > 2001
        error('PVMHC:DictionaryTooLarge', ...
            ['The frequency dictionary would exceed 2001 bins. Increase ' ...
            'FrequencyStep or narrow the selected band.']);
    end
    if isempty(frequencies) || frequencies(end) < highHz
        frequencies(end+1) = highHz;
    end
    dictionary = buildMotionDictionary(time, frequencies);
    outputSpectrum = complex(zeros(size(state.spectrum), 'single'));
    for levelIndex = 1:numel(levels)
        level = levels(levelIndex);
        phase = vmmGetPhaseLevel(state, pyramid, level);
        [acceleration, ~] = vmmJerkAwareWeight( ...
            phase, samplingRate, (lowHz+highHz)/2, p.Results.Beta);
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

        acceleration = acceleration .* correctionWeight;
        roiMask = rectangleMask(size(acceleration, 1), ...
            size(acceleration, 2), roi, state.sourceSize);
        correction = p.Results.BackgroundRetention .* acceleration;
        recovered = recoverRoiPhases(acceleration, roiMask, dictionary, ...
            p.Results.MaxAtoms, p.Results.RelativeTolerance);
        correctionFlat = reshape(correction, ...
            size(correction, 1)*size(correction, 2), state.frameCount);
        correctionFlat(roiMask(:), :) = recovered(roiMask(:), :);
        correction = reshape(correctionFlat, size(correction));
        outputSpectrum = vmmAccumulatePhaseLevel(state, pyramid, level, ...
            alpha .* correction, outputSpectrum);
        report(progressFcn, 0.30+0.50*levelIndex/numel(levels), ...
            sprintf('RGOMP: nivel %d de %d', levelIndex, numel(levels)));
    end
    outputSpectrum = vmmAddResidualBands(state, pyramid, outputSpectrum);
    vmmWriteMagnifiedVideo(state, outputSpectrum, outputFile, ...
        @(fraction, message) report(progressFcn, ...
        0.80+0.20*fraction, message));
    info = struct('outputFile', outputFile, 'frames', state.frameCount, ...
        'frameRate', state.frameRate, 'samplingRate', samplingRate, ...
        'bandHz', [lowHz highHz], 'alpha', alpha, 'roi', roi, ...
        'backgroundRetention', p.Results.BackgroundRetention, ...
        'maxAtoms', p.Results.MaxAtoms, 'pyramidType', pyramid.pyramidType);
end

function dictionary = buildMotionDictionary(time, frequencies)
% sin/cos pairs span the phases rho spaced by pi/10 in the paper.
    dictionary = zeros(numel(time), 2*numel(frequencies), 'double');
    column = 0;
    for frequencyIndex = 1:numel(frequencies)
        angle = 2*pi*frequencies(frequencyIndex).*time;
        column = column+1;
        dictionary(:, column) = sin(angle);
        column = column+1;
        dictionary(:, column) = cos(angle);
    end
    columnNorm = sqrt(sum(dictionary.^2, 1));
    columnNorm(columnNorm <= eps) = 1;
    dictionary = dictionary ./ columnNorm;
end

function mask = rectangleMask(height, width, roi, sourceSize)
    scaleX = width/sourceSize(2);
    scaleY = height/sourceSize(1);
    x1 = max(1, floor(roi(1)*scaleX));
    y1 = max(1, floor(roi(2)*scaleY));
    x2 = min(width, ceil((roi(1)+roi(3))*scaleX));
    y2 = min(height, ceil((roi(2)+roi(4))*scaleY));
    if x2 < x1 || y2 < y1
        error('PVMHC:ROIOutsideFrame', ...
            'The selected ROI does not overlap the processed image.');
    end
    mask = false(height, width);
    mask(y1:y2, x1:x2) = true;
end

function recovered = recoverRoiPhases(signal, roiMask, dictionary, ...
    maxAtoms, relativeTolerance)
% Orthogonal matching pursuit independently fits each selected spatial site.
    [height, width, frameCount] = size(signal);
    recovered = zeros(height*width, frameCount, 'single');
    pixelIndices = find(roiMask);
    for pixelIndex = 1:numel(pixelIndices)
        linearIndex = pixelIndices(pixelIndex);
        observed = double(reshape(signal(linearIndex+(0:frameCount-1)* ...
            height*width), frameCount, 1));
        if norm(observed) <= eps
            continue;
        end
        residual = observed;
        selected = zeros(1, maxAtoms);
        for iteration = 1:maxAtoms
            correlation = dictionary' * residual;
            [~, atom] = max(abs(correlation));
            if any(selected(1:iteration-1) == atom)
                break;
            end
            selected(iteration) = atom;
            activeAtoms = selected(1:iteration);
            coefficients = dictionary(:, activeAtoms) \ observed;
            residual = observed-dictionary(:, activeAtoms)*coefficients;
            if norm(residual) <= relativeTolerance*norm(observed)
                break;
            end
        end
        if any(selected)
            activeAtoms = selected(selected > 0);
            coefficients = dictionary(:, activeAtoms) \ observed;
            recovered(linearIndex, :) = single( ...
                dictionary(:, activeAtoms)*coefficients).';
        end
    end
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
