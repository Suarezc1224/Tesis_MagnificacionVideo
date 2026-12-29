function [csvPath,row] = vmmGuardarRendimiento(evaluationFolder,evaluation,videoType)
% Una fila por ejecución, con los parámetros capturados al procesar.
% [~,fila] = vmmGuardarRendimiento([],e,tipo) devuelve la fila para un lote.
    [nombre,filtroTemporal,tipo] = identificarConfiguracion( ...
        jsondecode(evaluation.parameters),string(evaluation.algorithm));
    indicador = "No";
    if nombre ~= "Ninguno", indicador = "Sí"; end

    row = table( ...
        string(evaluation.id), ...
        string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
        string(evaluation.algorithm), ...
        indicador, nombre, filtroTemporal, tipo, ...
        string(evaluation.inputPath), ...
        string(videoType), ...
        string(evaluation.resolution), ...
        evaluation.fpsInput, ...
        evaluation.frameCount, ...
        evaluation.durationSeconds, ...
        evaluation.processingSeconds, ...
        evaluation.fpsProcessing, ...
        evaluation.ramMaxMB, ...
        evaluation.ramIncrementalMB, ...
        evaluation.cpuAveragePercent, ...
        evaluation.snrDB, ...
        evaluation.ssim, ...
        evaluation.rmse, ...
        evaluation.errorAmplitudePercent, ...
        evaluation.errorFrequencyHz, ...
        string(evaluation.operationalClass), ...
        string(evaluation.parameters), ...
        string(evaluation.observations), ...
        'VariableNames', {'ID_Experimento', 'Fecha', 'Algoritmo', 'Complemento', ...
        'Nombre_Complemento', 'Filtro_Temporal', 'Tipo_Magnificacion', ...
        'Video', 'Tipo_Video', 'Resolucion', 'FPS_Entrada', ...
        'Numero_Cuadros', 'Duracion_Video_s', ...
        'Tiempo_Procesamiento_s', 'FPS_Procesamiento', ...
        'RAM_Maxima_MiB', 'RAM_Incremental_MiB', 'CPU_Promedio_pct', ...
        'SNR_dB', 'SSIM', 'RMSE', 'Error_Amplitud_pct', ...
        'Error_Frecuencia_Hz', 'Clasificacion_Operativa', ...
        'Parametros', 'Observaciones'});

    row.Factor_R = evaluation.processingRatio;
    row.Cuadros_Entrada = evaluation.inputFrameCount;
    row.FPS_Reproduccion = evaluation.playbackFs;
    row.RAM_Inicial_MiB = evaluation.ramStartMB;
    row.Muestras_RAM = evaluation.ramSamples;
    row.Tiempo_CPU_s = evaluation.cpuSeconds;
    row.Procesadores_Logicos = evaluation.processorCount;
    row.Equipo = string(getenv('COMPUTERNAME'));
    row.Plataforma = string(computer);
    row.Version_MATLAB = string(version);
    columnas36 = row.Properties.VariableNames;
    segundos = [];
    if isfield(evaluation,'stageSeconds'), segundos = evaluation.stageSeconds; end
    row = [row vmmColumnasEtapas(segundos,evaluation.processingSeconds)];
    columnas57 = row.Properties.VariableNames;
    if isfield(evaluation,'stageResources')
        [plantillas,campos]=vmmCamposRecursos();
        etapas=vmmNombresEtapas();
        row.Tiempo_Muestreo_s=evaluation.samplingSeconds;
        for i=1:numel(etapas)
            recurso=evaluation.stageResources.(etapas{i});
            for j=1:numel(campos)
                row.(sprintf(plantillas{j},etapas{i}))=recurso.(campos{j});
            end
        end
    end
    if isempty(evaluationFolder) && nargout==2
        csvPath = '';
        return
    end
    [csvPath,versionCSV] = vmmRutaRendimiento(evaluationFolder);
    if isfile(csvPath)
        previousRows = readtable(csvPath,'TextType','string');
        expectedNames = row.Properties.VariableNames;
        % Conservar las cabeceras históricas sin modificar sus filas.
        columnas34 = setdiff(columnas36,{'Filtro_Temporal','Tipo_Magnificacion'},'stable');
        columnas33 = setdiff(columnas34,{'Nombre_Complemento'},'stable');
        columnas32 = setdiff(columnas33,{'Complemento'},'stable');
        nombres = previousRows.Properties.VariableNames;
        anterior = isequal(nombres,columnas32) || isequal(nombres,columnas33) || ...
            isequal(nombres,columnas34) || isequal(nombres,columnas36) || ...
            (isequal(nombres,columnas57) && ~isequal(nombres,expectedNames));
        if ~isequal(nombres,expectedNames) && ~(anterior && versionCSV < 7)
            error('GUI:EvaluationCsvSchema', ...
                'El CSV existente no coincide con el esquema esperado; no se modificó.');
        end
        if any(strcmp(string(previousRows.ID_Experimento), ...
                string(evaluation.id)))
            return;
        end
        if anterior
            csvPath = fullfile(evaluationFolder, ...
                sprintf('Rendimiento_por_ejecucion_v%d.csv',versionCSV+1));
        end
    end
    if isfile(csvPath)
        writetable(row, csvPath, ...
            'WriteMode', 'append', 'WriteVariableNames', false);
    else
        writetable(row, csvPath);
    end
end

function [nombre,filtro,tipo] = identificarConfiguracion(p,algoritmo)
    % runColor guarda Canales tanto para la luminancia Y como para I/Q.
    tipo = "Movimiento";
    if isfield(p,'Canales'), tipo = "Color"; end
    metodo = "";
    filtro = "";
    if isfield(p,'Metodo'), metodo = string(p.Metodo); end
    if isfield(p,'FiltroTemporal')
        filtro = string(p.FiltroTemporal);
    elseif isfield(p,'Filtro')
        filtro = string(p.Filtro);
    elseif algoritmo == "Riesz Pyramid"
        filtro = "Butterworth pasabanda";
    end
    % Los complementos espaciales conservan el filtro temporal seleccionado.
    if metodo == "Phase-Based + GDGIF"
        nombre = "GDGIF";
    elseif metodo == "Bilateral Video Magnification Filter" || filtro == "BVMF"
        nombre = "BVMF";
        filtro = "Bilateral (BVMF)";
    elseif metodo == "Handheld Phase (RGOMP)"
        nombre = "Handheld";
        % Handheld aplica el filtrado Jerk-Aware antes de la reconstrucción RGOMP.
        filtro = "Jerk-Aware";
    elseif metodo == "Jerk-Aware Acceleration" || filtro == "JerkAware"
        nombre = "Jerk-Aware";
        filtro = "Jerk-Aware";
    elseif metodo == "Phase-Based + Guided Filter" || ...
            (isfield(p,'GuidedRadius') && p.GuidedRadius > 0) || ...
            (isfield(p,'guidedRadius') && p.guidedRadius > 0)
        nombre = "Guided Filter 2D";
    else
        nombre = "Ninguno";
    end
    switch filtro
        case {"Butterworth","differenceOfButterworths"}
            filtro = "Diferencia de Butterworth";
        case {"IIR","differenceOfIIR"}
            filtro = "Diferencia de IIR";
        case {"FIRWindowBP","FIR"}
            filtro = "FIR (Hamming)";
        case "ButterworthBP"
            filtro = "Butterworth pasabanda";
        case "IIRHz"
            filtro = "IIR diferencial (Hz)";
        case ""
            filtro = "Sin registrar";
    end
    if isfield(p,'PerfilTemporal') && strcmp(p.PerfilTemporal,'Comun')
        filtro = "Común · " + filtro;
    end
end
