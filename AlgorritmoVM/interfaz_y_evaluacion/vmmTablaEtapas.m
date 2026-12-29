function etapas=vmmTablaEtapas(t)
% Vista vertical. La fila de una etapa ausente conserva el ID y cero visitas.
    [nombres,internas]=vmmNombresEtapas();
    n=height(t);
    k=reshape(repelem(1:n,numel(nombres)),[],1);
    claves=intersect({'Escena','Descripcion','Algoritmo','Tipo_Magnificacion'}, ...
        t.Properties.VariableNames,'stable');
    etapas=t(k,claves);
    etapas.Etapa=repmat(string(nombres(:)),n,1);
    etapas.Interna=ismember(etapas.Etapa,internas);
    etapas.Segundos=columna('Tiempo_%s_s');
    etapas.Porcentaje=columna('Porcentaje_%s');
    if ismember('Visitas_Otros',t.Properties.VariableNames)
        [formatos,~,largos]=vmmCamposRecursos();
        for i=1:numel(formatos)
            etapas.(largos{i})=columna(formatos{i});
        end
        etapas.Ejecutada=etapas.Visitas>0;
        etapas.Procesadores_Logicos=reshape(t.Procesadores_Logicos(k),[],1);
    end
    if ismember('Referencia',t.Properties.VariableNames)
        etapas.Referencia=reshape(t.Referencia(k),[],1);
        etapas.Diferencia_s=columna('Delta_%s_s');
    end
    etapas.ID_Experimento=reshape(t.ID_Experimento(k),[],1);

    function x=columna(formato)
        campos=cellfun(@(e) sprintf(formato,e),nombres,'UniformOutput',false);
        x=reshape(t{:,campos}',[],1);
    end
end
