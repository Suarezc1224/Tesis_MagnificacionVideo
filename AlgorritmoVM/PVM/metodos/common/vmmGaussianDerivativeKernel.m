function kernel = vmmGaussianDerivativeKernel(targetHz, samplingRate, order)
%VMMGAUSSIANDERIVATIVEKERNEL Sample a Gaussian temporal derivative kernel.
% The second-order kernel is normalized to unit gain at targetHz.
    validateattributes(targetHz, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(samplingRate, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(order, {'numeric'}, ...
        {'scalar', 'integer', '>=', 1, '<=', 3});
    sigmaSamples = samplingRate / (4*sqrt(2)*targetHz);
    radius = max(2, ceil(3*sigmaSamples));
    timeSeconds = (-radius:radius) ./ samplingRate;
    sigmaSeconds = sigmaSamples / samplingRate;
    gaussian = exp(-(timeSeconds.^2) ./ (2*sigmaSeconds^2));
    switch order
        case 1
            kernel = -(timeSeconds ./ sigmaSeconds^2) .* gaussian;
        case 2
            kernel = ((timeSeconds.^2 ./ sigmaSeconds^4) - ...
                (1 ./ sigmaSeconds^2)) .* gaussian;
        case 3
            kernel = ((3*timeSeconds ./ sigmaSeconds^4) - ...
                (timeSeconds.^3 ./ sigmaSeconds^6)) .* gaussian;
    end
    kernel = kernel - mean(kernel);
    if order == 2
        response = abs(sum(kernel .* exp(-1i*2*pi*targetHz*timeSeconds)));
        if response <= eps
            error('VMM:DegenerateAccelerationKernel', ...
                'Acceleration kernel has negligible gain at targetHz.');
        end
        kernel = kernel ./ response;
    end
    kernel = single(kernel);
end
