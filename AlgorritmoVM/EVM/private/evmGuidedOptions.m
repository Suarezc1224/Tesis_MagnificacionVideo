function [radius, epsilon, suffix, etapa] = evmGuidedOptions(radius, epsilon, etapa)
% Opciones posteriores al callback de progreso. Radio cero conserva la ruta base.
    arguments
        radius (1,1) double {mustBeReal,mustBeFinite,mustBeInteger,mustBeNonnegative} = 0
        epsilon (1,1) double {mustBeReal,mustBeFinite,mustBePositive} = 0.01
        etapa (1,1) function_handle = @(~) []
    end
    suffix = '';
    if radius > 0
        suffix = sprintf('_GF2D_r%d_eps%.12g',radius,epsilon);
    end
end
