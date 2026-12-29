function testVideoISO()
% Pruebas de la adaptación temporal de Jin. Sin mediciones en cámara.
    gris = @(n) repmat(uint8(n),[35 47 3]);
    [unico,p] = vmmVideoISO({gris(100)},1);
    assert(isequal(unico,gris(100)) && all(p.sigmaYCbCr==1));
    % En campos constantes sólo sobrevive DC tras sumar las ventanas.
    % N=5, delta=4, suma de ventana=16, c*sigma^2=64*8^2.
    p.sigmaYCbCr = [8 1 1];
    grupo = {gris(104),gris(104),gris(100),gris(104),gris(104)};
    y = vmmVideoISO(grupo,3,p);
    aporte = 4*(64*8^2)/((16*4)^2+64*8^2);
    assert(isequal(y,gris(100+4*aporte/5)) && ~isequal(y,unico));
    % Un corte en el primer vecino bloquea también al segundo de ese lado.
    assert(isequal(vmmVideoISO({gris(100),gris(220),gris(104)},1,p),unico));
    disp('Cuadro único, fusión Wiener, solapamiento y corte correctos.');

    carpeta = tempname;
    mkdir(carpeta);
    borrar = onCleanup(@() rmdir(carpeta,'s'));
    ruta = fullfile(carpeta,'control.avi');
    w = VideoWriter(ruta,'Uncompressed AVI');
    w.FrameRate = 30;
    open(w);
    [u,v] = ndgrid(1:48,1:64);
    originales = cell(1,7);
    for k = 1:7
        base = 90+mod((17*u+13*v+u.*v+k).^2,19)+30*(v>24+k);
        originales{k} = uint8(cat(3,base+2*k,base,base-3*k));
        writeVideo(w,originales{k});
    end
    close(w);
    [rutaISO,liberar,op] = vmmPreprocesarISO(ruta,carpeta,'Jin2025');
    assert(isa(liberar,'onCleanup') && op.sigmaYCbCr(1)>1);
    lector = VideoReader(rutaISO);
    assert(lector.FrameRate==30 && lector.Width==64 && lector.Height==48);
    cambioTemporal = false;
    for k = 1:7
        tramo = max(1,k-2):min(7,k+2);
        esperado = vmmVideoISO(originales(tramo),find(tramo==k),op);
        actual = readFrame(lector);
        assert(isequal(actual,esperado),'Vecindad temporal incorrecta en %d.',k);
        cambioTemporal = cambioTemporal || ~isequal(actual,vmmVideoISO(originales(k),1,op));
    end
    assert(~hasFrame(lector) && cambioTemporal);
    clear lector liberar
    assert(~isfile(rutaISO) && isfile(ruta));
    disp('Siete cuadros consecutivos, ventana móvil y extremos correctos.');
end
