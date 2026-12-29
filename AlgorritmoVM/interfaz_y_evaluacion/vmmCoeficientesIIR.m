function [b,a] = vmmCoeficientesIIR(tipo,fl,fh)
% Auxiliar histórico exclusivo de vmmFiltroComun.
% Frecuencias en ciclos por muestra. La salida usa dos registros por serie.
    assert(0<fl && fl<fh && fh<0.5,'Banda temporal fuera de Nyquist.');
    switch tipo
        case 'ButterworthBP'
            [b,a] = butter(1,2*[fl fh],'bandpass');
        case 'IIRHz'
            % Diferencia de dos pasabajos exponenciales a -3 dB en sus cortes.
            d = 2*sin(pi*[fl fh]).^2;
            r = sqrt(d.^2+2*d)-d;
            b = (r(2)-r(1))*[1 -1 0];
            a = conv([1 r(1)-1],[1 r(2)-1]);
        otherwise
            error('VM:FiltroIIR','Filtro recursivo desconocido.');
    end
end
