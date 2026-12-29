function vmmGuardarEncuesta(fichas,trabajo,destino)
% Una sesión de medición, varias vistas de los mismos identificadores.
    csv=fullfile(destino,'Comparacion_VM.csv');
    if ~isfile(csv)
        vmmExportarComparacion(fichas,trabajo,destino,[],true);
    end
    t=readtable(csv,'TextType','string','Encoding','UTF-8');
    assert(height(t)==24 && ismember('Video_guardado',t.Properties.VariableNames), ...
        'VMM:Encuesta','La carpeta no pertenece a la exportación completa.');
    registros=cell(height(t),1);
    for i=1:height(t)
        r=t(i,:);
        base="Casos/"+r.Escena+"/"+r.Escena+"_"+r.Algoritmo;
        assert(ismember(r.Escena,fichas.Escena) && ismember(r.Algoritmo,["EVM","PVM","Riesz"]) ...
            && r.Video_guardado==base+".avi" && r.Metadatos==base+".json" && ...
            r.Excel_individual==base+".xlsx",'VMM:Ruta','Revise las rutas individuales.');
        raiz=fullfile(trabajo,r.Escena);
        dato=load(fullfile(raiz,r.Algoritmo+".mat"),'fila','entrada','evaluacion');
        assert(dato.fila.ID_Experimento==r.ID_Experimento && ...
            isequaln(dato.entrada,fichas(fichas.Escena==r.Escena,:)), ...
            'VMM:Mezcla','El ID o la ficha no corresponde a esta pasada.');
        registros{i}=removevars(dato.fila,'AVI');
        registros{i}.Observaciones=r.Observaciones;
        avi=char(fullfile(destino,r.Video_guardado));
        meta=char(fullfile(destino,r.Metadatos));
        fprintf('Guardando %s (%d/24)\n',r.ID_Experimento,i);
        if ~isfile(avi) && ~isfile(meta)
            [p,tag]=parametros(r);
            provisional=[tempname(char(raiz)) '.avi'];
            vmmGuardarVideo(avi,char(dato.entrada.Video),char(dato.fila.AVI), ...
                provisional,tag,p,dato.evaluacion);
        end
        m=jsondecode(fileread(meta));
        assert(isfile(avi) && string(m.id)==r.ID_Experimento && m.inputFrames==r.Cuadros_Entrada && ...
            m.outputFrames==r.Numero_Cuadros,'VMM:Salida','Revise el guardado de %s.',r.ID_Experimento);
        individual=fullfile(destino,base+".csv");
        libro=fullfile(destino,r.Excel_individual);
        if ~isfile(libro) || ~ismember("Resumen",sheetnames(libro))
            vmmExportarExcel(individual,r);
        end
    end
    carpeta=fullfile(destino,'Resultados_Evaluacion');
    if ~isfolder(carpeta), mkdir(carpeta); end
    nativo=vmmRutaRendimiento(carpeta);
    % Las filas proceden de vmmGuardarRendimiento durante la medición.
    porEtapa=fullfile(carpeta,'Recursos_por_etapa.csv');
    if ismember('Visitas_Otros',t.Properties.VariableNames) && ~isfile(porEtapa)
        writetable(vmmTablaEtapas(t),porEtapa,'Encoding','UTF-8');
    end
    if ~isfile(nativo)
        writetable(vertcat(registros{:}),nativo,'Encoding','UTF-8');
    end
    [~,nombre]=fileparts(char(nativo));
    general=fullfile(carpeta,[nombre '.xlsx']);
    if ~isfile(general) || ~ismember("Resumen",sheetnames(general))
        vmmExportarExcel(nativo,t);
    end
    disp('GUARDADO_COMPLETO');
end

function [p,tag]=parametros(r)
    a=jsondecode(r.Parametros);
    p=struct('alpha',a.Alpha,'fs',a.Fs_Hz,'low',a.f_low_Hz,'high',a.f_high_Hz, ...
        'method',char(r.Algoritmo),'profile',a.PerfilTemporal,'mode',char(r.Tipo_Magnificacion), ...
        'implementation','AlgorritmoVM-1','guidedEnabled',false,'ROI',[], ...
        'MemoriaRGB','Automática','EjecucionRGB',a.EjecucionRGB, ...
        'timeBase','Reloj del clip preparado','captureBasis',char(r.Origen_captura), ...
        'sourceFsHz',r.Fs_fuente_Hz,'effectiveFsHz',r.Fs_captura_efectiva_Hz, ...
        'captureDurationSeconds',r.Duracion_captura_s,'captureRatio',r.Factor_R_captura);
    if r.Tipo_Magnificacion=="Color"
        p.filter=a.FiltroTemporal;
        p.channels=a.Canales;
        p.spatialReduction=a.ReduccionEspacial;
        if r.Algoritmo=="EVM", p.gaussianLevel=3; end
        tag=sprintf('%s_Color%s_%s_flow%.12g_fhigh%.12g_alpha%.12g_fs%.12g', ...
            p.method,p.channels,p.filter,p.low,p.high,p.alpha,p.fs);
    else
        tag=sprintf('%s_alpha%.12g_flow%.12g_fhigh%.12g_fs%.12g',p.method,p.alpha,p.low,p.high,p.fs);
        switch r.Algoritmo
            case "EVM"
                p.filter=a.Filtro; p.lambda=a.Lambda_c; p.chroma=a.Croma;
                if isfield(a,'BloqueEspacial'), p.BloqueEspacial=a.BloqueEspacial; end
                tag=[tag sprintf('_filter%s_lambda%g_chroma%g',p.filter,p.lambda,p.chroma)];
            case "PVM"
                p.filter=a.FiltroTemporal; p.pyramid=a.Piramide; p.sigma=a.Sigma;
                p.method='Phase-Based'; p.scaleVideo=a.ScaleVideo;
                tag=[tag sprintf('_filter%s_pyr%s_sigma%g_ori4',p.filter,p.pyramid,p.sigma)];
            case "Riesz"
                p.filter=a.FiltroTemporal; p.sigma=a.Sigma; p.levels=a.Levels;
                p.MemoriaRGB='Cuadro a cuadro';
                tag=[tag sprintf('_filterButterworth_order1_sigma%g_levelsAll',p.sigma)];
        end
    end
end
