function resumen = resumir_rendimiento(csvPath)
% Resume las ejecuciones guardadas de la misma configuración y equipo.
    if nargin==0
        carpeta = fileparts(fileparts(mfilename('fullpath')));
        destino = fullfile(carpeta,'resultados','Resultados_Evaluacion');
        csvPath = vmmRutaRendimiento(destino);
    end
    if ~isfile(csvPath)
        error('VMM:SinRegistros','Aún no hay ejecuciones guardadas en %s.',csvPath);
    end
    tbl = readtable(csvPath,'TextType','string');
    claves = {'Algoritmo','Video','Tipo_Video','Parametros','Resolucion', ...
        'FPS_Entrada','Equipo','Plataforma','Version_MATLAB'};
    campos = intersect({'Complemento','Nombre_Complemento','Filtro_Temporal', ...
        'Tipo_Magnificacion'},tbl.Properties.VariableNames,'stable');
    claves = [claves(1),campos,claves(2:end)];
    metricas = {'Tiempo_Procesamiento_s','FPS_Procesamiento','RAM_Inicial_MiB', ...
        'RAM_Maxima_MiB','RAM_Incremental_MiB','CPU_Promedio_pct','Factor_R'};
    % Un dato de agrupación ausente debe conservar la fila en el informe.
    for nombre = claves
        valores = string(tbl.(nombre{1}));
        valores(ismissing(valores)) = "Sin registrar";
        tbl.(nombre{1}) = valores;
    end
    [grupo,resumen] = findgroups(tbl(:,claves));
    resumen.Ejecuciones = splitapply(@numel,grupo,grupo);
    resumen.MetaCincoAlcanzada = resumen.Ejecuciones>=5;
    for k=1:numel(metricas)
        nombre = metricas{k};
        valores = double(tbl.(nombre));
        valores(~isfinite(valores)) = NaN;
        n = splitapply(@(x) sum(~isnan(x)),valores,grupo);
        resumen.([nombre '_N']) = n;
        resumen.([nombre '_Media']) = splitapply(@(x) mean(x,'omitnan'),valores,grupo);
        desv = splitapply(@(x) std(x,0,'omitnan'),valores,grupo);
        desv(n<2) = NaN;
        resumen.([nombre '_DE']) = desv;
    end
end
