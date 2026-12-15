function outputSpectrum = vmmAccumulatePhaseLevel( ...
    state, pyramid, level, phaseCorrection, outputSpectrum)
%VMMACCUMULATEPHASELEVEL Reconstruct one phase-modified pyramid level.
    rows = pyramid.filterIndices{level, 1};
    columns = pyramid.filterIndices{level, 2};
    filter = pyramid.croppedFilters{level};
    if ~isequal(size(phaseCorrection), ...
            [size(filter, 1), size(filter, 2), state.frameCount])
        error('VMM:CorrectionSize', ...
            'Phase correction has an unexpected size for pyramid level %d.', level);
    end
    for frameIndex = 1:state.frameCount
        originalResponse = ifft2(ifftshift(filter .* ...
            state.spectrum(rows, columns, frameIndex)));
        modifiedResponse = originalResponse .* ...
            exp(1i .* phaseCorrection(:, :, frameIndex));
        contribution = 2 .* (filter .* fftshift(fft2(modifiedResponse)));
        outputSpectrum(rows, columns, frameIndex) = ...
            outputSpectrum(rows, columns, frameIndex) + contribution;
    end
end
