function x = vmmFiltroComun(x,fl,fh,tipo)
% Auxiliar histórico de la comparación de perfiles. Los motores actuales no lo usan.
% Tiempo en la tercera dimensión. fl y fh en ciclos por muestra (Hz/Fs).
    assert(0<fl && fl<fh && fh<0.5,'Banda temporal fuera de Nyquist.');
    n = size(x,3);
    assert(n>=3,'Se requieren al menos tres cuadros.');
    espectral=ismember(tipo,{'Ideal','FIR'});
    switch tipo
        case 'Ideal'
            f = min(0:n-1,n:-1:1)/n;
            h = f>=fl-1e-12 & f<=fh+1e-12;
            assert(any(h),'La banda no contiene frecuencias de la FFT. Amplíe la banda o use más cuadros.');
        case 'FIR'
            % Misma ventana Hamming centrada y convolución circular de FIRWindowBP.
            m = floor((n-1)/2);
            h = zeros(1,n);
            h(mod(-m:m,n)+1) = fir1(2*m,2*[fl fh],hamming(2*m+1));
            h = fft(h);
        case {'ButterworthBP','IIRHz'}
            [b,a] = vmmCoeficientesIIR(tipo,fl,fh);
        otherwise
            error('VM:FiltroComun','Filtro temporal desconocido.');
    end
    % Dividir sólo en el espacio para conservar la historia temporal completa.
    forma = size(x);
    x = reshape(x,[],n);
    paso = max(1,floor(2^20/n));
    for i=1:paso:size(x,1)
        filas = i:min(i+paso-1,size(x,1));
        y = double(x(filas,:));
        if espectral
            y = real(ifft(fft(y-mean(y,2),[],2).*h,[],2));
        else
            y = filter(b,a,y-y(:,1),[],2);
        end
        x(filas,:) = y;
    end
    x = reshape(x,forma);
end
