function pyramid = vmmCreatePhasePyramid(imageSize, pyramidType)
%VMMCREATEPHASEPYRAMID Build the complex steerable-pyramid filters.
% Requires the getFilters/getFilterIDX/maxSCFpyrHt helpers in PVM/pyrToolsExt.
    if nargin < 2 || isempty(pyramidType)
        pyramidType = 'halfOctave';
    end
    validateattributes(imageSize, {'numeric'}, ...
        {'vector', 'numel', 2, 'integer', 'positive'});
    height = imageSize(1);
    width = imageSize(2);
    maxHeight = floor(log2(min(height, width))) - 2;
    switch pyramidType
        case 'octave'
            orientations = 4;
            filters = getFilters([height width], 2.^(0:-1:-maxHeight), 4);
        case 'halfOctave'
            orientations = 8;
            filters = getFilters([height width], 2.^(0:-0.5:-maxHeight), ...
                8, 'twidth', 0.75);
        case 'smoothHalfOctave'
            orientations = 8;
            filters = getFiltersSmoothWindow([height width], 8, ...
                'filtersPerOctave', 2, 'height', maxHeight);
        case 'quarterOctave'
            orientations = 8;
            filters = getFiltersSmoothWindow([height width], 8, ...
                'filtersPerOctave', 4, 'height', maxHeight);
        otherwise
            error('VMM:PyramidType', ...
                'Unsupported pyramidType: %s.', pyramidType);
    end
    switch pyramidType
        case 'octave', scalesPerOctave=1;
        case 'quarterOctave', scalesPerOctave=4;
        otherwise, scalesPerOctave=2;
    end
    for filterIndex = 1:numel(filters)
        filters{filterIndex} = single(filters{filterIndex});
    end
    [croppedFilters, filterIndices] = getFilterIDX(filters);
    pyramid = struct('imageSize', [height width], ...
        'filters', {filters}, 'croppedFilters', {croppedFilters}, ...
        'filterIndices', {filterIndices}, ...
        'levels', 2:numel(filters)-1, 'orientations', orientations, ...
        'pyramidType', pyramidType, 'scalesPerOctave', scalesPerOctave);
end
