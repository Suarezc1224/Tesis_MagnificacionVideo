function [delta,rango] = evmIncrementoColor(signal,alpha,fs,filter,targetHz,parameter,etapa,rango)
    if nargin<8, rango=[]; end
% Incremento de Y en el tercer nivel gaussiano (original = nivel 1).
% Takeda et al. 2022, ec. 3-8 y 2018, ec. 1-6 y 10. Tiempo en cuadros.
    if nargin<7, etapa=@(~) []; end
    validateattributes(signal,{'single','double'},{'real','finite','nonempty'});
    validateattributes(alpha,{'numeric'},{'scalar','real','finite','nonnegative'});
    validateattributes(fs,{'numeric'},{'scalar','real','finite','positive'});
    validateattributes(targetHz,{'numeric'},{'scalar','real','finite','positive','<',fs/2});
    validateattributes(parameter,{'numeric'},{'scalar','real','finite','positive'});
    filter = validatestring(filter,{'BVMF','JerkAware'});
    assert(size(signal,3)*targetHz>=fs,'Se necesita al menos un ciclo de la frecuencia objetivo.');
    etapa('FiltradoTemporal');
    if strcmp(filter,'BVMF')
        sigma = fs*sqrt(2)/(2*pi*targetHz);
        radius = ceil(fs/targetHz);
    else
        sigma = fs/(4*sqrt(2)*targetHz);
        radius = max(2,ceil(3*sigma));
    end
    t = -radius:radius;
    gaussian = exp(-0.5*(t/sigma).^2);
    % Signo para sumar la variación en fase. Ganancia unitaria en la frecuencia objetivo.
    kernel = (1-(t/sigma).^2).*gaussian;
    kernel = kernel-mean(kernel);
    gain = sum(kernel.*cos(2*pi*targetHz*t/fs));
    assert(gain>eps,'Respuesta temporal degenerada en la frecuencia objetivo.');
    kernel = kernel/gain;
    temporal = @(x,h) imfilter(x,reshape(h,1,1,[]),'replicate','conv');
    % Retirar la componente continua evita modular el brillo medio con los pesos.
    centered = signal-mean(signal,3);
    if strcmp(filter,'BVMF')
        deviation = centered-temporal(centered,ones(size(t))/numel(t));
        % parameter es una diferencia de Y en [0,1]. El peso vale 1/2 en el umbral.
        etapa('Complemento');
        weight = exp(-log(2)*(deviation./parameter).^2);
        etapa('FiltradoTemporal');
        filtered = temporal(centered.*weight,kernel);
        etapa('Amplificacion');
        delta = alpha.*filtered;
    else
        jerkKernel = (3*t/sigma^4-t.^3/sigma^6).*gaussian;
        jerk = abs(temporal(centered,jerkKernel));
        etapa('Complemento');
        if isempty(rango)
            rango=[min(jerk,[],'all') max(jerk,[],'all')];
        end
        if nargout>1, delta=[]; return; end % Solo estadísticos para la pasada global.
        minimum = rango(1);
        span = rango(2)-minimum;
        if span>0
            smoothness = max(0,1-(jerk-minimum)./span);
        else
            smoothness = ones(size(signal),'like',signal);
        end
        % Ec. 6 con dos reducciones por dos (lambda=1/4), sin propagación.
        etapa('FiltradoTemporal');
        filtered = temporal(centered,kernel);
        etapa('Amplificacion');
        delta = alpha.*filtered.*smoothness.^(4*parameter);
    end
end
