function [ruta,versionCSV] = vmmRutaRendimiento(carpeta)
% El guardado y el resumen usan el mismo registro activo.
    for versionCSV = 5:-1:2
        ruta = fullfile(carpeta,sprintf('Rendimiento_por_ejecucion_v%d.csv',versionCSV));
        if isfile(ruta), return; end
    end
end
