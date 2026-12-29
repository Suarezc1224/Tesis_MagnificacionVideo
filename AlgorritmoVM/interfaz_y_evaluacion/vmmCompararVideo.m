function csv=vmmCompararVideo(video,modo,alfa,banda,carpeta,avisar,tipo)
% VMMCOMPARARVIDEO Procesar una entrada a su tasa de reproducción y exportar
% original, EVM, PVM y Riesz junto al CSV de costo por ejecución (Windows).
% Las tres familias usan la banda del lote con su propio filtro de referencia.
% Ejemplo: csv=vmmCompararVideo('entrada.mp4','Movimiento',10,[1 3],destino)
    if nargin<6, avisar=@(mensaje) fprintf('%s\n',mensaje); end
    if nargin<7, tipo="Sin clasificar"; end
    tipo=string(validatestring(tipo,{'Real','Sintética','Sin clasificar'}));
    validateattributes(alfa,{'numeric'},{'real','finite','positive','scalar'});
    validateattributes(banda,{'numeric'},{'real','finite','positive','numel',2,'increasing'});
    modo=string(validatestring(modo,{'Movimiento','Color','Intensidad'}));
    canal="IQ";
    if modo=="Intensidad", modo="Color"; canal="Y"; end
    assert(~isfile(fullfile(carpeta,'Comparacion_VM.csv')) && ...
        ~isfolder(fullfile(carpeta,'Casos','V01')) && ...
        ~isfile(fullfile(carpeta,'Videos','V01_Comparativo.mp4')) && ...
        ~isfile(fullfile(carpeta,'Ver_comparacion.html')), ...
        'VMM:Existe','Elija otra carpeta para evitar sobrescribir resultados.');
    v=VideoReader(char(video));
    [~,nombre]=fileparts(video);
    nombre=char(nombre);
    ficha=table("V01",string(nombre(1:min(33,end))), ...
        string(fullfile(v.Path,v.Name)),tipo,modo,string(sprintf('%dx%d',v.Width,v.Height)), ...
        v.NumFrames,v.FrameRate,alfa,banda(1),banda(2), ...
        'VariableNames',{'Escena','Descripcion','Video','Tipo_video','Magnificacion', ...
        'Resolucion','Cuadros','FPS','Alfa','Desde_Hz','Hasta_Hz'});
    if modo=="Color", ficha.Canal=canal; end
    clear v
    trabajo=tempname;
    mkdir(trabajo);
    limpiar=onCleanup(@() rmdir(trabajo,'s'));
    vmmMedirTrio(ficha,fullfile(trabajo,ficha.Escena),avisar);
    csv=vmmExportarComparacion(ficha,trabajo,carpeta,avisar);
end
