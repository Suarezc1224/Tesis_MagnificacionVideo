function detalle = vmmColumnasEtapas(segundos,total)
% Una fila por ejecución. Sin instrumentación, todo el desglose queda ausente.
    [nombres,internas] = vmmNombresEtapas();
    valores = NaN(size(nombres));
    porcentajes = valores;
    dominante = "Sin registrar";
    if ~isempty(segundos)
        valores = cellfun(@(nombre) segundos.(nombre),nombres);
        assert(isfinite(total) && total>0 && all(isfinite(valores) & valores>=0) ...
            && abs(sum(valores)-total)<=1e-9*max(1,total), ...
            'VMM:CierreEtapas','Los tiempos por etapa no concuerdan con el total.');
        porcentajes = 100*valores/total;
        candidatos = valores(ismember(nombres,internas));
        if any(candidatos>0)
            dominante = strjoin(string(internas(candidatos==max(candidatos)))," + ");
        end
    end
    detalle = array2table([valores porcentajes],'VariableNames', ...
        [strcat('Tiempo_',nombres,'_s'),strcat('Porcentaje_',nombres)]);
    detalle.Etapa_Interna_Dominante = dominante;
end
