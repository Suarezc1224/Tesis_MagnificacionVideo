function texto=vmModoRGB(bytes)
% Descripción efectiva para el visor y los registros de procesamiento.
if isinf(bytes)
    texto='En RAM';
else
    texto=sprintf('Bloques de %.4g MiB',bytes/2^20);
end
end
