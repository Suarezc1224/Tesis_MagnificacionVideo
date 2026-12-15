function outputSpectrum = vmmAddResidualBands(state, pyramid, outputSpectrum)
%VMMADDRESIDUALBANDS Preserve the unmodified high- and low-pass residuals.
    residualLevels = [1, numel(pyramid.filters)];
    for level = residualLevels
        rows = pyramid.filterIndices{level, 1};
        columns = pyramid.filterIndices{level, 2};
        residualFilter = pyramid.croppedFilters{level}.^2;
        for frameIndex = 1:state.frameCount
            outputSpectrum(rows, columns, frameIndex) = ...
                outputSpectrum(rows, columns, frameIndex) + ...
                state.spectrum(rows, columns, frameIndex) .* residualFilter;
        end
    end
end
