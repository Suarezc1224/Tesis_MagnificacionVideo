function vmmVisorVM(t,destino)
% El HTML local no necesita servidor ni acceso a los archivos de la tesis.
    plantilla=fullfile(fileparts(mfilename('fullpath')),'comparacion_vm.html');
    fid=fopen(plantilla,'r','n','UTF-8');
    assert(fid>=0,'VMM:Visor','No se pudo leer la plantilla del visor.');
    html=native2unicode(fread(fid,Inf,'*uint8')','UTF-8');
    fclose(fid);
    etapas=vmmNombresEtapas();
    incluir={'Escena','Descripcion','Algoritmo','Tipo_Magnificacion','Resolucion', ...
        'FPS_Reproduccion','Alfa','Desde_Hz','Hasta_Hz','Comparativo','Tiempo_Procesamiento_s', ...
        'Calculo_interno_s','CPU_Promedio_pct','Tiempo_CPU_s','RAM_Inicial_MiB', ...
        'RAM_Maxima_MiB','RAM_Incremental_MiB','Muestras_RAM','FPS_Procesamiento', ...
        'Factor_R','Clasificacion_Operativa','Numero_Cuadros'};
    datos=table2struct(t(:,incluir));
    if ismember('Video_guardado',t.Properties.VariableNames)
        for j=1:height(t)
            datos(j).Archivos=char(erase(t.Video_guardado(j),'.avi'));
            datos(j).Rcaptura=t.Factor_R_captura(j);
        end
    end
    for i=1:height(t)
        datos(i).s=t{i,strcat('Tiempo_',etapas,'_s')};
        if ismember('Visitas_Otros',t.Properties.VariableNames)
            [formatos,campos]=vmmCamposRecursos();
            for k=1:numel(campos)
                columnas=cellfun(@(e) sprintf(formatos{k},e),etapas,'UniformOutput',false);
                datos(i).(campos{k})=t{i,columnas};
            end
            datos(i).muestreo=t.Tiempo_Muestreo_s(i);
        end
        if ismember('Filtro_Temporal',t.Properties.VariableNames)
            datos(i).Filtro_Temporal=t.Filtro_Temporal(i);
        end
        if t.Tipo_Magnificacion(i)=="Color" && ismember('Parametros',t.Properties.VariableNames)
            p=jsondecode(t.Parametros(i));
            if isfield(p,'Canales'), datos(i).Canal=p.Canales; end
        end
    end
    json=strrep(jsonencode(datos),'<','\u003c');
    html=strrep(html,'/*DATOS_VM*/[]',json);
    archivo=fullfile(destino,'Ver_comparacion.html');
    assert(~isfile(archivo),'VMM:Existe','Ya existe el visor de esta carpeta.');
    fid=fopen(archivo,'w','n','UTF-8');
    assert(fid>=0,'VMM:Visor','No se pudo escribir el visor.');
    cerrar=onCleanup(@() fclose(fid));
    fprintf(fid,'%s',html);
end
