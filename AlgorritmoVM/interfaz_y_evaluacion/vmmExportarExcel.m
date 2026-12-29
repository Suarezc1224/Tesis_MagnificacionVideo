function archivo=vmmExportarExcel(csv,detalle)
% Guardado Excel de la interfaz. El lote adjunta las vistas por caso.
    [carpeta,nombre]=fileparts(char(csv));
    archivo=fullfile(carpeta,[nombre '.xlsx']);
    ejecuciones=readtable(csv,'TextType','string','Encoding','UTF-8');
    resumen=resumir_rendimiento(csv);
    if nargin>=2
        assert(isequal(ejecuciones.ID_Experimento,detalle.ID_Experimento), ...
            'VMM:IDs','Los registros y la hoja de costos no coinciden.');
        costo=detalle(:,{'Escena','Descripcion','Algoritmo','Tiempo_Procesamiento_s', ...
            'Calculo_interno_s','FPS_Procesamiento','CPU_Promedio_pct','RAM_Maxima_MiB', ...
            'RAM_Incremental_MiB','Factor_R','Referencia','Diferencia_total_s', ...
            'Mayor_aporte_interno','Aporte_interno_s','Clasificacion_Operativa', ...
            'Ejecucion_RGB','Factor_R_captura','Origen_captura'});
        writetable(costo,archivo,'Sheet','Costos');
        [nombres,internas]=vmmNombresEtapas();
        n=height(detalle);
        writetable(vmmTablaEtapas(detalle),archivo,'Sheet','Etapas');
        if n>1
            writetable(detalle,archivo,'Sheet','Comparacion');
            pares=cell(n,1); pos=0;
            for escena=unique(detalle.Escena,'stable')'
                j=find(detalle.Escena==escena);
                for par=nchoosek(j(:)',2)'
                    [~,orden]=sort(detalle.Tiempo_Procesamiento_s(par),'descend');
                    a=par(orden(1)); b=par(orden(2));
                    campos=strcat('Tiempo_',nombres,'_s');
                    delta=detalle{a,campos}-detalle{b,campos};
                    valor=delta; valor(~ismember(nombres,internas))=-Inf;
                    [aporte,indice]=max(valor);
                    principal=string(nombres{indice});
                    if aporte<=0, principal="Ninguno"; aporte=0; end
                    pos=pos+1;
                    pares{pos}=[table(escena,detalle.Algoritmo(a),detalle.Algoritmo(b), ...
                        detalle.Tiempo_Procesamiento_s(a)-detalle.Tiempo_Procesamiento_s(b), ...
                        principal,aporte,'VariableNames',{'Escena','Metodo_A','Metodo_B', ...
                        'Total_A_menos_B_s','Mayor_aporte_interno','Aporte_s'}), ...
                        array2table(delta,'VariableNames',strcat('Delta_',nombres,'_s'))];
                end
            end
            writetable(vertcat(pares{:}),archivo,'Sheet','Parejas');
        end
    elseif ismember('Visitas_Otros',ejecuciones.Properties.VariableNames)
        writetable(vmmTablaEtapas(ejecuciones),archivo,'Sheet','Etapas');
    end
    writetable(ejecuciones,archivo,'Sheet','Ejecuciones');
    writetable(resumen,archivo,'Sheet','Resumen');
end
