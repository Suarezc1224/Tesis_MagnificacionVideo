function testTiemposEtapas()
% Prueba del registro con metadatos de control, sin leer ni crear videos.
    raiz = tempname;
    mkdir(raiz);
    limpieza = onCleanup(@() rmdir(raiz,'s'));
    t = tic;
    [etapa,fin] = vmmCronometro(t);
    nombres = vmmNombresEtapas();
    for k = 1:2
        for j = 1:numel(nombres), etapa(nombres{j}); end
    end
    total = toc(t);
    medidas = fin(total);
    campos = strcat('Tiempo_',nombres,'_s');
    porcentajes = strcat('Porcentaje_',nombres);
    fila = vmmColumnasEtapas(medidas,total);
    assert(abs(sum(fila{:,campos})-total)<1e-10 && all(fila{:,campos}>=0));
    assert(abs(sum(fila{:,porcentajes})-100)<1e-8);
    debeFallar(@() vmmColumnasEtapas(medidas,total+1),'VMM:CierreEtapas');

    e = struct('id',"a1",'algorithm',"EVM/Ideal",'inputPath',"control.avi", ...
        'parameters',jsonencode(struct('Filtro','Ideal','Fs_Hz',30)), ...
        'resolution',"640x480",'fpsInput',30,'frameCount',30,'durationSeconds',1, ...
        'processingSeconds',10,'fpsProcessing',3,'ramMaxMB',NaN,'ramIncrementalMB',NaN, ...
        'cpuAveragePercent',NaN,'snrDB',NaN,'ssim',NaN,'rmse',NaN, ...
        'errorAmplitudePercent',NaN,'errorFrequencyHz',NaN,'operationalClass',"Control", ...
        'observations',"Prueba",'processingRatio',10,'inputFrameCount',30,'playbackFs',30, ...
        'ramStartMB',NaN,'ramSamples',0,'cpuSeconds',NaN,'processorCount',4);
    e.stageSeconds = cell2struct(num2cell(zeros(size(nombres))),nombres,2);
    e.stageSeconds.Lectura = 5;
    e.stageSeconds.Descomposicion = 4;
    e.stageSeconds.FiltradoTemporal = 1;
    guardar = @(datos) vmmGuardarRendimiento(raiz,datos,"Sintética");
    ruta = guardar(e);
    guardar(e);
    original = readtable(ruta,'TextType','string');
    assert(width(original)==57 && height(original)==1);
    assert(original.Etapa_Interna_Dominante=="Descomposicion");
    assert(original.Porcentaje_Lectura==50 && original.Tiempo_Suavizado_s==0);
    e.id = "a2";
    e.stageSeconds.Lectura = 4;
    e.stageSeconds.FiltradoTemporal = 2;
    guardar(e);
    e.id = "b1";
    e.algorithm = "Riesz Pyramid";
    e.stageSeconds.Descomposicion = 1;
    e.stageSeconds.Reconstruccion = 3;
    guardar(e);
    s = resumir_rendimiento(ruta);
    a = find(s.Algoritmo=="EVM/Ideal");
    b = find(s.Algoritmo=="Riesz Pyramid");
    assert(s.Tiempo_Lectura_s_N(a)==2 && s.Tiempo_Lectura_s_Media(a)==4.5);
    assert(abs(s.Tiempo_Lectura_s_DE(a)-sqrt(.5))<1e-10 && isnan(s.Tiempo_Lectura_s_DE(b)));
    [d,delta] = comparar_etapas(s,a,b);
    assert(d.Etapa(1)=="Descomposicion" && d.Diferencia_A_menos_B_s(1)==3);
    assert(sum(d.Diferencia_A_menos_B_s)==delta && delta==0);
    s.Video(a) = "otro.avi";
    debeFallar(@() comparar_etapas(s,a,b),'VMM:Grupos');
    s.Video(a) = s.Video(b);
    s.Tipo_Magnificacion(:) = "Color";
    s.Parametros(a) = jsonencode(struct('Canales','Y'));
    s.Parametros(b) = jsonencode(struct('Canales','IQ'));
    debeFallar(@() comparar_etapas(s,a,b),'VMM:Canales');
    e.id = "b2";
    guardar(rmfield(e,'stageSeconds'));
    s = resumir_rendimiento(ruta);
    assert(s.Tiempo_Lectura_s_N(b)==1);
    debeFallar(@() comparar_etapas(s,a,b),'VMM:SinEtapas');

    % Cada archivo heredado conserva sus filas y se abre la versión siguiente.
    vieja = original(:,1:36);
    quitar = {'Filtro_Temporal','Tipo_Magnificacion','Nombre_Complemento','Complemento'};
    for n = [36 34 33 32]
        carpeta = fullfile(raiz,num2str(n));
        mkdir(carpeta);
        previa = fullfile(carpeta,'Rendimiento_por_ejecucion_v5.csv');
        tabla = removevars(vieja,quitar(1:36-n));
        writetable(tabla,previa);
        contenido = fileread(previa);
        antigua = resumir_rendimiento(previa);
        assert(antigua.Ejecuciones==1 && ~ismember('Tiempo_Lectura_s_N',antigua.Properties.VariableNames));
        nueva = vmmGuardarRendimiento(carpeta,e,"Sintética");
        assert(strcmp(nueva,vmmRutaRendimiento(carpeta)) && endsWith(nueva,'v6.csv'));
        assert(strcmp(fileread(previa),contenido) && width(readtable(nueva))==57);
    end
    % El esquema de recursos comparte las fronteras al reingresar en una etapa.
    [cambio,cierre,muestra,inicio]=vmmCronometro();
    cambio('Lectura'); cambio('Lectura'); cambio('Descomposicion');
    cambio('Lectura'); pausa=.26; pause(pausa); muestra(1,'control');
    total=toc(inicio);
    [e.stageSeconds,medicion]=cierre(total);
    for nombre=string(fieldnames(medicion))'
        e.(nombre)=medicion.(nombre);
    end
    assert(e.stageResources.Lectura.visits==2 && e.stageResources.Descomposicion.visits==1);
    if isfinite(e.ramMaxMB)
        assert(e.ramSamples>=6 && e.stageResources.Lectura.ramSamples>=5);
    end
    e.processingSeconds=total;
    e.id="controlConRecursos";
    anterior=fileread(nueva);
    [nuevo,fila]=vmmGuardarRendimiento(carpeta,e,"Sintética");
    assert(endsWith(nuevo,'v7.csv') && strcmp(fileread(nueva),anterior) && ...
        width(fila)==128 && fila.Visitas_Complemento==0 && isnan(fila.Tiempo_CPU_Complemento_s));
    vertical=vmmTablaEtapas(fila);
    assert(height(vertical)==10 && sum(vertical.Visitas)==4 && all(vertical.Segundos>=0));
    assert(strcmp(vmmGuardarRendimiento(carpeta,e,"Sintética"),nuevo) && height(readtable(nuevo))==1);
    disp('Registro, cierre, comparación y compatibilidad de etapas correctos.');
end

function debeFallar(f,identificador)
    try
        f();
    catch ex
        assert(strcmp(ex.identifier,identificador),'Error inesperado. %s',ex.message);
        return
    end
    error('Se esperaba el error %s.',identificador);
end
