function op = vmmHandheldOperators()
% Shared kernels for the interactive and memory-bounded PVM drivers.
    op = struct('dictionary', @buildMotionDictionary, 'mask', @rectangleMask, ...
        'recover', @recoverRoiPhases, 'resize', @resizeWeightStack);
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
