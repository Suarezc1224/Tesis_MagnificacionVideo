function trabajo=vmmProcesarEncuesta(manifiesto,destino,trabajo,fase)
% Procesa los ocho originales de encuesta. La fase guardar solo usa esta pasada.
% En caso de interrupción, use el directorio de trabajo impreso al empezar.
    if nargin<3 || isempty(trabajo), trabajo=tempname; end
    if nargin<4, fase='todo'; end
    fase=validatestring(fase,{'medir','guardar','todo'});
    previo=path;
    restaurar=onCleanup(@() path(previo));
    configurar_vm();
    app=fileparts(fileparts(mfilename('fullpath')));
    for nombre=["phaseAmplify","rieszMagnifyVideo","amplify_spatial_lpyr_temporal_ideal", ...
            "ideal_bandpassing","magnificarColorPiramide","vmmGuardarRendimiento","vmmCronometro", ...
            "vmmMedirTrio","vmmWriteResultMetadata","writeLabeledVideo","vmmExportarComparacion"]
        assert(startsWith(which(char(nombre)),[app filesep]),'Revisar ruta de %s',nombre);
    end
    assert(~isfile(fullfile(destino,'Comparacion_VM.csv')) || strcmp(fase,'guardar'), ...
        'VMM:Existe','Elija otro destino para la nueva medición.');
    t=readtable(manifiesto,'TextType','string','Encoding','UTF-8');
    assert(isequal(t.Escena,compose("O%02d",(1:8)')) && all(t.Complemento=="No") && ...
        numel(unique(t.Video))==8 && all(isfile(t.Video)) && all(t.Cuadros==10*t.FPS), ...
        'VMM:Encuesta','Se requieren los ocho originales de la encuesta sin complementos.');
    fichas=t(:,{'Escena','Descripcion','Video','Tipo_video','Magnificacion','Resolucion', ...
        'Cuadros','FPS','Alfa','Desde_Hz','Hasta_Hz'});
    fprintf('Trabajo: %s\n',trabajo);
    if ~strcmp(fase,'guardar')
        for i=[7 5 8 6 4 1 3 2]
            filas=vmmMedirTrio(fichas(i,:),fullfile(trabajo,t.Escena(i)));
            assert(all(filas.Numero_Cuadros==t.Cuadros(i)) && all(filas.Complemento=="No"));
        end
        disp('MEDICION_TERMINADA');
    end
    if ~strcmp(fase,'medir')
        vmmGuardarEncuesta(fichas,trabajo,destino);
    end
end
