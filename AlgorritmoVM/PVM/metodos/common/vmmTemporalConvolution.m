function output = vmmTemporalConvolution(input, kernel)
%VMMTEMPORALCONVOLUTION Apply a centered temporal kernel with replicate edges.
    validateattributes(input, {'single', 'double'}, ...
        {'nonempty', 'real', 'finite'});
    validateattributes(kernel, {'single', 'double'}, ...
        {'vector', 'nonempty', 'real', 'finite'});
    kernel = reshape(kernel, 1, 1, []);
    radius = floor(numel(kernel) / 2);
    frameCount = size(input, 3);
    output = zeros(size(input), 'like', input);
    for kernelIndex = 1:numel(kernel)
        offset = kernelIndex - radius - 1;
        sourceIndices = min(frameCount, max(1, (1:frameCount) + offset));
        output = output + input(:, :, sourceIndices) .* kernel(kernelIndex);
    end
end
