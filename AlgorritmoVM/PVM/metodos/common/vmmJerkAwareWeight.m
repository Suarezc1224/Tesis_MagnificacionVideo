function [acceleration, weight] = vmmJerkAwareWeight( ...
    phase, samplingRate, targetHz, beta, etapa)
%VMMJERKAWAREWEIGHT Compute acceleration response and normalized jerk mask.
% The paper defines the Gaussian-smoothed third derivative and the
% min/max-normalized smoothness raised to beta.
    if nargin<5, etapa = @(~) []; end
    validateattributes(beta, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    etapa('FiltradoTemporal');
    accelerationKernel = vmmGaussianDerivativeKernel( ...
        targetHz, samplingRate, 2);
    jerkKernel = vmmGaussianDerivativeKernel(targetHz, samplingRate, 3);
    acceleration = vmmTemporalConvolution(phase, accelerationKernel);
    jerk = abs(vmmTemporalConvolution(phase, jerkKernel));
    etapa('Complemento');
    jerkMin = min(jerk(:));
    jerkMax = max(jerk(:));
    if jerkMax - jerkMin <= eps('single')
        smoothness = ones(size(jerk), 'single');
    else
        normalizedJerk = (jerk - jerkMin) ./ (jerkMax - jerkMin);
        smoothness = 1 - normalizedJerk;
    end
    weight = single(max(0, min(1, smoothness)).^beta);
end
