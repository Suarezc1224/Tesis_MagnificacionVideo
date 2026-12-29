function outputSpectrum = vmmAccumulatePhaseLevel( ...
    state, pyramid, level, phaseCorrection, outputSpectrum, etapa)
%VMMACCUMULATEPHASELEVEL Reconstruct one phase-modified pyramid level.
    if nargin < 6, etapa = @(~) []; end
    rows = pyramid.filterIndices{level, 1};
    columns = pyramid.filterIndices{level, 2};
    filter = pyramid.croppedFilters{level};
    if ~isequal(size(phaseCorrection), ...
            [size(filter, 1), size(filter, 2), state.frameCount])
        error('VMM:CorrectionSize', ...
            'Phase correction has an unexpected size for pyramid level %d.', level);
    end
    for frameIndex = 1:state.frameCount
        etapa('Descomposicion');
        originalResponse = ifft2(ifftshift(filter .* ...
            state.spectrum(rows, columns, frameIndex)));
        etapa('Amplificacion');
        modifiedResponse = originalResponse .* ...
            exp(1i .* phaseCorrection(:, :, frameIndex));
        etapa('Reconstruccion');
        contribution = 2 .* (filter .* fftshift(fft2(modifiedResponse)));
        outputSpectrum(rows, columns, frameIndex) = ...
            outputSpectrum(rows, columns, frameIndex) + contribution;
    end
end
