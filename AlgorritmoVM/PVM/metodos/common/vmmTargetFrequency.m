function frequency = vmmTargetFrequency(filter, filterIndices, imageSize)
%VMMTARGETFREQUENCY Estimate a subband center frequency in radians/pixel.
    rows = filterIndices{1};
    columns = filterIndices{2};
    rowFrequency = ((rows - (floor(imageSize(1)/2) + 1)) ./ imageSize(1));
    columnFrequency = ((columns - (floor(imageSize(2)/2) + 1)) ./ imageSize(2));
    [u, v] = meshgrid(columnFrequency, rowFrequency);
    magnitude = abs(filter);
    support = magnitude >= 0.5 * max(magnitude(:));
    radius = hypot(u(support), v(support));
    frequency = 2*pi*mean(radius(:));
    if isempty(frequency) || ~isfinite(frequency) || frequency <= 0
        frequency = 2*pi / max(imageSize);
    end
end
