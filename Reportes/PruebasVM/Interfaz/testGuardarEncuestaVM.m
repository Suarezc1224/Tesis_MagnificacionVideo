function testGuardarEncuestaVM(destino)
% Verificar las salidas definitivas desde disco sin volver a magnificar.
    csv=fullfile(destino,'Comparacion_VM.csv');
    t=readtable(csv,'TextType','string','Encoding','UTF-8');
    base=fullfile(destino,'Resultados_Evaluacion','Rendimiento_por_ejecucion_v2');
    nativo=readtable([base '.csv'],'TextType','string','Encoding','UTF-8');
    ancho=width(nativo);
    assert(height(nativo)==24 && ismember(ancho,[57 128]) && width(t)==ancho+36 && ...
        isequal(t.Properties.VariableNames(1:ancho),nativo.Properties.VariableNames));
    assert(all(isfile(nativo.Video)) && numel(unique(t.ID_Experimento))==24);
    nativo.Video=t.Video;
    assert(isequaln(nativo,t(:,1:ancho)),'El CSV de la interfaz difiere del consolidado.');
    if ancho==128, testRecursosEtapas(t,destino); end
    [etapas,internas]=vmmNombresEtapas();
    seg=t{:,strcat('Tiempo_',etapas,'_s')};
    assert(all(isfinite(seg) & seg>=0,'all') && all(t.Tiempo_Complemento_s==0) && ...
        all(abs(sum(seg(:,ismember(etapas,internas)),2)-t.Calculo_interno_s)<1e-7));
    assert(all(t.Perfil_temporal=="Referencia") && all(t.Numero_Cuadros==t.Cuadros_Entrada));
    for i=1:height(t)
        r=t(i,:);
        assert(abs(r.Duracion_captura_s-r.Cuadros_Entrada*r.Paso_fuente/r.Fs_fuente_Hz)<1e-7);
        [R,clase]=vmmBatchClass(r.Tiempo_Procesamiento_s,r.Duracion_captura_s,r.Cuadros_Entrada,r.Numero_Cuadros);
        assert(abs(r.Factor_R_captura-R)<1e-7 && string(clase)==r.Clasificacion_captura);
        if r.Escena=="O04"
            assert(r.Duracion_captura_s==1.25 && r.FPS_Reproduccion==25 ...
                && abs(r.Factor_R_captura-8*r.Factor_R)<1e-7);
        else
            assert(abs(r.Factor_R_captura-r.Factor_R)<1e-7);
        end
        p=jsondecode(r.Parametros);
        assert(p.Fs_Hz==r.FPS_Entrada && p.Alpha==r.Alfa && p.f_low_Hz==r.Desde_Hz && p.f_high_Hz==r.Hasta_Hz);
        m=jsondecode(fileread(fullfile(destino,r.Metadatos)));
        assert(string(m.id)==r.ID_Experimento && string(m.codeVersion)=="AlgorritmoVM-1" && ...
            replace(string(m.inputFile),filesep,'/')==replace(string(fullfile( ...
                fileparts(fileparts(fileparts(destino))),r.Video)),filesep,'/') && ...
            m.effectiveCaptureFs==r.Fs_captura_efectiva_Hz && ...
            abs(m.captureRatio-r.Factor_R_captura)<1e-7 && ...
            m.inputFrames==r.Cuadros_Entrada && m.outputFrames==r.Numero_Cuadros && ...
            m.parameters.fs==r.FPS_Entrada && m.parameters.alpha==r.Alfa && ...
            m.parameters.low==r.Desde_Hz && m.parameters.high==r.Hasta_Hz && ...
            string(m.parameters.EjecucionRGB)==r.Ejecucion_RGB && ...
            abs(m.processingSeconds-r.Tiempo_Procesamiento_s)<1e-7 && ...
            abs(m.ramPeakMB-r.RAM_Maxima_MiB)<1e-7 && abs(m.cpuAveragePercent-r.CPU_Promedio_pct)<1e-7);
        assert(all(abs(cellfun(@(s) m.stageSeconds.(s),etapas)-seg(i,:))<1e-7));
        assert(string(sprintf('%dx%d',m.contentWidth,m.contentHeight))==r.Resolucion);
        v=VideoReader(char(fullfile(destino,r.Video_guardado)));
        assert(v.Width==m.contentWidth && v.Height>m.contentHeight && abs(v.FrameRate-r.FPS_Reproduccion)<.01);
        n=0;
        while hasFrame(v)
            im=readFrame(v); n=n+1;
            if n==1
                assert(max(im(m.contentHeight+1:end,:,:),[],'all')>80,'No se encontró la etiqueta del AVI.');
            end
        end
        assert(n==r.Numero_Cuadros);
        clear v
        libro(fullfile(destino,r.Excel_individual),r);
        fprintf('Verificado %s\n',r.ID_Experimento);
    end
    libro([base '.xlsx'],t);
    fprintf('ENTREGA_OK %d columnas, %d filas, %d cuadros de AVI.\n',width(t),height(t),sum(t.Numero_Cuadros));
end

function libro(archivo,t)
    nombres=sheetnames(archivo);
    esperadas=["Costos","Etapas","Ejecuciones","Resumen"];
    if height(t)>1, esperadas=[esperadas "Comparacion" "Parejas"]; end
    assert(numel(nombres)==numel(esperadas) && all(ismember(esperadas,nombres)));
    leer=@(hoja) readtable(archivo,'Sheet',hoja,'TextType','string','VariableNamingRule','preserve');
    e=leer('Ejecuciones'); c=leer('Costos'); f=leer('Etapas'); s=leer('Resumen');
    assert(isequal(e.ID_Experimento,t.ID_Experimento) && all(abs(e.Tiempo_Procesamiento_s-t.Tiempo_Procesamiento_s)<1e-7));
    assert(height(c)==height(t) && height(s)==height(t) && all(s.Ejecuciones==1) && ...
        all(abs(c.CPU_Promedio_pct-t.CPU_Promedio_pct)<1e-7) && ...
        all(abs(c.RAM_Maxima_MiB-t.RAM_Maxima_MiB)<1e-7));
    assert(height(f)==10*height(t) && all(abs(sum(reshape(f.Segundos,10,[]),1)'-t.Tiempo_Procesamiento_s)<1e-7));
    if ismember('Visitas_Otros',t.Properties.VariableNames)
        x=vmmTablaEtapas(t);
        [~,~,largos]=vmmCamposRecursos();
        assert(isequal(f.ID_Experimento,x.ID_Experimento) && isequal(f.Etapa,x.Etapa));
        for i=1:numel(largos)
            real=f.(largos{i});
            original=x.(largos{i});
            assert(all((isnan(real)&isnan(original)) | abs(real-original)<1e-6));
        end
    end
    if height(t)>1
        juntos=leer('Comparacion'); pares=leer('Parejas');
        assert(isequal(juntos.ID_Experimento,t.ID_Experimento) && height(pares)==24);
        campos=strcat('Delta_',vmmNombresEtapas(),'_s');
        assert(all(abs(sum(pares{:,campos},2)-pares.Total_A_menos_B_s)<1e-7));
    end
end
