function c0075a20()
% Desde la raíz. No reanuda la cola de los 17 archivos.
    ids={'C0075'};
    carpeta=fullfile(pwd,'Data','resultados','Camara1080_a20','C0075');
    control=readtable(fullfile(pwd,'Data','resultados','Camara1080','equivalencia.csv'));
    assert(height(control)==6 && all(control.rmsRGB8<=.25))
    for m={'EVM','Riesz','PVM'}
        lote1080(m{1},ids,20);
        medir1080(ids,20);
        meta=jsondecode(fileread(fullfile(carpeta,[m{1} '.json'])));
        video=jsondecode(fileread(fullfile(carpeta,[m{1} '_lectura.json'])));
        assert(meta.alpha==20 && meta.fs==1000 && video.fps==25 && video.cuadros==588)
        assert(video.ancho==1920 && video.alto==1080)
    end
    disp('C0075 alpha 20. Tres videos completos y medidos.')
end
