function salida = vmmDenoiseISO(cuadro,sigma)
% Wiener espacial por canal. Sigma se expresa en niveles de RGB de 8 bits.
    validateattributes(cuadro,{'uint8'},{'nonempty','size',[NaN NaN 3]});
    validateattributes(sigma,{'numeric'},{'real','scalar','finite','nonnegative'});
    salida = cuadro;
    if sigma == 0, return; end
    [alto,ancho,~] = size(cuadro);
    filas = [1 1:alto alto];
    columnas = [1 1:ancho ancho];
    ventana = ones(3)/9;
    ruido = double(sigma)^2;
    for c = 1:3
        x = double(cuadro(filas,columnas,c));
        media = conv2(x,ventana,'valid');
        varianza = max(0,conv2(x.^2,ventana,'valid') - media.^2);
        peso = max(0,varianza-ruido)./max(varianza,ruido);
        salida(:,:,c) = uint8(media + peso.*(x(2:end-1,2:end-1)-media));
    end
end
