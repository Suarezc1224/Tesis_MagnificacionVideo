% FILTERED = ideal_bandpassing(INPUT,DIM,WL,WH,SAMPLINGRATE)
% 
% Apply ideal band pass filter on INPUT along dimension DIM.
% 
% WL: lower cutoff frequency of ideal band pass filter
% WH: higher cutoff frequency of ideal band pass filter
% SAMPLINGRATE: sampling rate of INPUT
% 
% Copyright (c) 2011-2012 Massachusetts Institute of Technology, 
% Quanta Research Cambridge, Inc.
%
% Authors: Hao-yu Wu, Michael Rubinstein, Eugene Shih, 
% License: Please refer to the LICENCE file
% Date: June 2012
%
function filtered = ideal_bandpassing(input, dim, wl, wh, samplingRate)

    if (dim > size(size(input),2))
        error('Exceed maximum dimension');
    end

    % Keep the permutation even when a single channel becomes a trailing
    % singleton dimension and MATLAB omits it from size(input_shifted).
    order = [dim:ndims(input), 1:dim-1];
    input_shifted = permute(input,order);
    Dimensions = size(input_shifted);
    
    n = Dimensions(1);
    
    
    % Use the same integer bin for each conjugate pair. Allow roundoff
    % in the two inclusive cutoffs without rounding to the nearest bin.
    bins = min(0:n-1, n:-1:1);
    limits = double([wl wh])*n/double(samplingRate);
    tol = 8*eps(max(1,abs(limits)));
    mask = bins >= ceil(limits(1)-tol(1)) & bins <= floor(limits(2)+tol(2));
    
    Dimensions(1) = 1;
    mask = mask(:);
    mask = repmat(mask, Dimensions);

    
    F = fft(input_shifted,[],1);
    
    F(~mask) = 0;
    
    filtered = real(ifft(F,[],1));
    
    filtered = ipermute(filtered,order);
    
end
