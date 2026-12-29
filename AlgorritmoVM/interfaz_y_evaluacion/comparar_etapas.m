function [detalle,diferenciaTotal] = comparar_etapas(resumen,a,b)
% COMPARAR_ETAPAS Descompone la diferencia de medias A menos B en segundos.
% Seleccione dos filas de resumir_rendimiento para el mismo video y equipo.
    [nombres,internas] = vmmNombresEtapas();
    campos = strcat('Tiempo_',nombres,'_s');
    medias = strcat(campos,'_Media');
    conteos = strcat(campos,'_N');
    claves = {'Video','Tipo_Video','Resolucion','FPS_Entrada','Cuadros_Entrada', ...
        'Numero_Cuadros','Tipo_Magnificacion','Equipo','Plataforma','Version_MATLAB'};
    assert(all(ismember([claves,medias,conteos],resumen.Properties.VariableNames)), ...
        'VMM:SinEtapas','El registro carece del desglose necesario.');
    assert(isscalar(a) && isscalar(b) && a~=b,'VMM:Grupos','Seleccione dos grupos distintos.');
    par = resumen([a b],:);
    datos = string(par{:,claves});
    assert(all(datos(1,:)==datos(2,:)) && ~any(ismissing(datos) | datos=="Sin registrar",'all') ...
        && all(par.Numero_Cuadros==par.Cuadros_Entrada) && all(str2double(par.Numero_Cuadros)>0), ...
        'VMM:Grupos','Se requieren el mismo video completo, modo, captura y equipo.');
    if par.Tipo_Magnificacion(1)=="Color"
        p = jsondecode(par.Parametros(1));
        q = jsondecode(par.Parametros(2));
        assert(strcmp(p.Canales,q.Canales),'VMM:Canales','Compare el mismo canal de color.');
    end
    tiempos = par{:,medias};
    totales = par.Tiempo_Procesamiento_s_Media;
    assert(all(par{:,conteos}==par.Ejecuciones,'all') && ...
        all(par.Tiempo_Procesamiento_s_N==par.Ejecuciones) && ...
        all(isfinite(tiempos) & tiempos>=0,'all') && ...
        all(abs(sum(tiempos,2)-totales)<=1e-8*max(1,totales)), ...
        'VMM:SinEtapas','Faltan tiempos de etapa o no suman el total.');
    diferenciaTotal = totales(1)-totales(2);
    detalle = table(string(nombres(:)),ismember(nombres(:),internas), ...
        tiempos(1,:)',tiempos(2,:)',(tiempos(1,:)-tiempos(2,:))', ...
        'VariableNames',{'Etapa','Interna','Media_A_s','Media_B_s','Diferencia_A_menos_B_s'});
    detalle = sortrows(detalle,'Diferencia_A_menos_B_s','descend');
end
