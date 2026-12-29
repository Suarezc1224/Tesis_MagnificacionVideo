function [ruta,limpiar,ajustes] = vmmPreprocesarISO(fuente,carpeta,perfil,progreso)
% Conservar limpiar hasta que el motor termine todas sus lecturas.
% 'Jin2025' procesa video, 'Rabie2004' procesa cuadros. Un número usa Wiener.
    if nargin < 4, progreso = []; end
    ruta = fuente;
    limpiar = [];
    ajustes = [];
    if ischar(perfil) || (isstring(perfil) && isscalar(perfil))
        perfil = char(perfil);
        assert(ismember(perfil,{'Jin2025','Rabie2004'}),'VM:PerfilISO','Perfil ISO desconocido.');
    else
        validateattributes(perfil,{'numeric'},{'real','scalar','finite','nonnegative'});
        if perfil == 0, return; end
    end

    lector = VideoReader(fuente);
    ruta = [tempname(carpeta) '.avi'];
    limpiar = onCleanup(@() retirarTemporal(ruta));
    ajustes = escribir(lector,ruta,perfil,progreso);
end

function ajustes = escribir(lector,ruta,perfil,progreso)
    escritor = VideoWriter(ruta,'Uncompressed AVI');
    escritor.FrameRate = lector.FrameRate;
    open(escritor);
    cerrar = onCleanup(@() close(escritor));
    n = 0;
    if isnumeric(perfil)
        ajustes = struct('method','WienerRGB','window',3,'sigmaRGB8',perfil, ...
            'boundary','replicate','temporal',false);
    end
    video = strcmp(perfil,'Jin2025');
    cola = {};
    centro = 1;
    while hasFrame(lector) || centro<=numel(cola)
        if video
            % Sólo originales. En los extremos usar los vecinos disponibles.
            while numel(cola)<centro+2 && hasFrame(lector)
                cola{end+1} = readFrame(lector); %#ok<AGROW>
            end
            if n==0
                [filtrado,ajustes] = vmmVideoISO(cola,centro);
            else
                filtrado = vmmVideoISO(cola,centro,ajustes);
            end
            if centro==3
                cola(1) = [];
            else
                centro = centro+1;
            end
        elseif isnumeric(perfil)
            filtrado = vmmDenoiseISO(readFrame(lector),perfil);
        else
            [filtrado,ajustes] = vmmRabieISO(readFrame(lector));
        end
        writeVideo(escritor,filtrado);
        n = n+1;
        if ~isempty(progreso) && (n == 1 || mod(n,10) == 0)
            progreso(n);
        end
    end
    assert(n > 0,'VM:SinCuadros','No se pudo leer ningún cuadro para reducir el ruido.');
end

function retirarTemporal(ruta)
    if isfile(ruta), delete(ruta); end
end
