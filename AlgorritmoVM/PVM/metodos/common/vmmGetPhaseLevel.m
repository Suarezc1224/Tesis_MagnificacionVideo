function phase = vmmGetPhaseLevel(state, pyramid, level, etapa)
%VMMGETPHASELEVEL Return temporally unwrapped phase relative to frame one.
    if nargin < 4, etapa = @(~) []; end
    rows = pyramid.filterIndices{level, 1};
    columns = pyramid.filterIndices{level, 2};
    filter = pyramid.croppedFilters{level};
    frameCount = state.frameCount;
    bandSize = size(filter);
    phase = zeros(bandSize(1), bandSize(2), frameCount, 'single');
    for frameIndex = 1:frameCount
        etapa('Descomposicion');
        response = ifft2(ifftshift(filter .* ...
            state.spectrum(rows, columns, frameIndex)));
        etapa('FaseAmplitud');
        phase(:, :, frameIndex) = angle(response);
    end
    phase = unwrap(phase, [], 3);
    phase = phase - phase(:, :, 1);
end
