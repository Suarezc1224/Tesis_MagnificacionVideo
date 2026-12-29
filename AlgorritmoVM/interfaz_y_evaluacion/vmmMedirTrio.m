function ejecuciones = vmmMedirTrio(ficha,trabajo,avisar)
% VMMMEDIRTRIO Procesa una referencia completa con las tres rutas base.
% Los AVI y puntos de continuación son privados del directorio de trabajo.
    if nargin<3, avisar=@(mensaje) fprintf('%s\n',mensaje); end
    assert(~ismember('FiltroComun',ficha.Properties.VariableNames), ...
        'VMM:PerfilTemporal','El lote debe usar los filtros de referencia de cada método.');
    assert(height(ficha)==1 && isfile(ficha.Video) && ...
        ismember(ficha.Magnificacion,["Movimiento" "Color"]) && ...
        isfinite(ficha.Alfa) && ficha.Alfa>=0 && ficha.Desde_Hz>0 && ...
        ficha.Desde_Hz<ficha.Hasta_Hz && ficha.Hasta_Hz<ficha.FPS/2, ...
        'VMM:Entrada','Compruebe el archivo, el modo, la ganancia y la banda.');
    previo=path;
    restaurar=onCleanup(@() path(previo));
    if ~isfolder(trabajo), mkdir(trabajo); end
    [n,fr]=contar(ficha.Video,ficha);
    assert(n==ficha.Cuadros,'VMM:Formato','El recuento de entrada no coincide con la ficha.');
    metodos=["EVM" "PVM" "Riesz"];
    resultados=cell(3,1);
    for k=1:3
        metodo=metodos(k);
        marca=fullfile(trabajo,metodo+".mat");
        if isfile(marca)
            datos=load(marca,'fila','entrada');
            assert(isequaln(datos.entrada,ficha) && isfile(datos.fila.AVI), ...
                'VMM:Continuacion','Los temporales no corresponden a esta entrada.');
            resultados{k}=datos.fila;
            continue
        end
        avisar(ficha.Escena+" · "+ficha.Descripcion+" · "+metodo);
        configurar_vm(char(metodo));
        carpeta=fullfile(trabajo,metodo);
        if ~isfolder(carpeta), mkdir(carpeta); end
        [fila,evaluacion]=ejecutar(ficha,metodo,char(carpeta),n,fr);
        entrada=ficha;
        save(marca,'fila','entrada','evaluacion');
        resultados{k}=fila;
        avisar(sprintf('%s · %s terminado en %.2f s',ficha.Escena,metodo,fila.Tiempo_Procesamiento_s));
    end
    ejecuciones=vertcat(resultados{:});
end

function [n,fr]=contar(archivo,f)
    lector=VideoReader(char(archivo));
    fr=lector.FrameRate;
    assert(abs(fr-f.FPS)<.01 && ...
        sprintf('%dx%d',lector.Width,lector.Height)==string(f.Resolucion), ...
        'VMM:Formato','La frecuencia o resolución difiere de la ficha.');
    n=0;
    while hasFrame(lector), readFrame(lector); n=n+1; end
end

function [fila,e]=ejecutar(f,metodo,carpeta,n,fr)
    entrada=char(f.Video);
    salida=fullfile(carpeta,'salida.avi');
    a=f.Alfa; lo=f.Desde_Hz; hi=f.Hasta_Hz; fs=f.FPS;
    color=f.Magnificacion=="Color";
    p=struct('Fs_Hz',fs,'Alpha',a,'f_low_Hz',lo,'f_high_Hz',hi);
    p.PerfilTemporal='Referencia';
    if color
        p.FiltroTemporal='Ideal'; p.Canales='IQ'; p.ReduccionEspacial=4;
        if ismember('Canal',f.Properties.VariableNames)
            p.Canales=validatestring(f.Canal,{'IQ','Y'});
        end
    elseif metodo=="EVM"
        p.Filtro='Ideal'; p.Lambda_c=16; p.Croma=0; p.BloqueEspacial=4096;
    elseif metodo=="PVM"
        p.FiltroTemporal='FIRWindowBP'; p.Piramide='octave'; p.Sigma=3; p.ScaleVideo=1;
    else
        p.FiltroTemporal='Butterworth pasabanda'; p.Sigma=2; p.Levels=[];
    end
    [etapa,fin,muestrear,t]=vmmCronometro();
    if color
        bytes=magnificarColorPiramide(char(metodo),entrada,salida,a,lo,hi,fs,muestrear, ...
            struct('channels',p.Canales,'filter',p.FiltroTemporal,'profile',p.PerfilTemporal,'guidedRadius',0),etapa);
    elseif metodo=="EVM"
        [salida,bytes]=amplify_spatial_lpyr_temporal_ideal(entrada,carpeta,a,16,lo,hi,fs,0,muestrear,0,.01,etapa,4096);
    elseif metodo=="PVM"
        [archivo,bytes]=phaseAmplify(entrada,a,lo,hi,fs,carpeta,'sigma',3,'pyrType','octave', ...
            'scaleVideo',1,'temporalFilter',@FIRWindowBP,'progressFcn',muestrear,'Etapa',etapa);
        salida=fullfile(carpeta,archivo);
    else
        rieszMagnifyVideo(entrada,salida,a,lo,hi,'SamplingRate',fs,'Sigma',2, ...
            'Verbose',false,'ProgressFcn',muestrear,'Etapa',etapa);
    end
    seg=toc(t);
    [etapas,recursos]=fin(seg);
    assert(isfinite(recursos.cpuSeconds) && isfinite(recursos.ramMaxMB), ...
        'VMM:Recursos','No se pudieron medir CPU y RAM del proceso.');
    if ~color && metodo=="Riesz"
        p.EjecucionRGB='Cuadro a cuadro';
    else
        p.EjecucionRGB=vmModoRGB(bytes);
        if isfinite(bytes) && isfield(p,'BloqueEspacial'), p=rmfield(p,'BloqueEspacial'); end
    end
    assert(isfile(salida) && etapas.Complemento==0 && etapas.Lectura>0 && ...
        etapas.Descomposicion>0 && etapas.FiltradoTemporal>0 && etapas.Amplificacion>0 && ...
        etapas.Reconstruccion>0 && etapas.Escritura>0,'VMM:Tiempo','Salida o tiempos incompletos.');
    no=contar(salida,f);
    [r,clase]=vmmBatchClass(seg,n/fs,n,no);
    e=struct('id',f.Escena+"-"+metodo+"-"+string(datetime('now','Format','yyyyMMddHHmmssSSS')), ...
        'algorithm',metodo,'inputPath',entrada,'parameters',jsonencode(p), ...
        'resolution',f.Resolucion,'fpsInput',fs,'frameCount',no,'inputFrameCount',n, ...
        'playbackFs',fr,'durationSeconds',n/fs,'processingSeconds',seg,'fpsProcessing',no/seg, ...
        'processingRatio',r,'operationalClass',clase, ...
        'stageSeconds',etapas,'snrDB',NaN,'ssim',NaN,'rmse',NaN,'errorAmplitudePercent',NaN, ...
        'errorFrequencyHz',NaN,'observations','Clip completo hasta AVI. Montaje y verificación excluidos. Calidad sin medir.');
    for campo=string(fieldnames(recursos))'
        e.(campo)=recursos.(campo);
    end
    [~,fila]=vmmGuardarRendimiento([],e,f.Tipo_video);
    fila.AVI=string(salida);
end
