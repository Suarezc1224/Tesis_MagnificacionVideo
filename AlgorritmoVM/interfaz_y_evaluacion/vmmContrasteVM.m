function [detalle,texto]=vmmContrasteVM(t,metodos,soloInternas)
% Contraste descriptivo, una fila por método. Reordenar al cambiar la vista.
    [campos,internas]=vmmNombresEtapas();
    etiquetas=["Lectura","Descomposición","Fase o amplitud","Filtro temporal", ...
        "Suavizado","Amplificación","Complemento","Reconstrucción","Escritura","Otros"];
    dentro=ismember(campos,internas);
    filas=t(ismember(t.Algoritmo,metodos),:);
    assert(height(filas)==2 && numel(unique(filas.Algoritmo))==2 && ...
        filas.Escena(1)==filas.Escena(2) && filas.Video(1)==filas.Video(2), ...
        'VMM:Pareja','Se necesitan dos métodos del mismo video.');
    x=filas{:,strcat('Tiempo_',campos,'_s')};
    if soloInternas, usar=dentro; else, usar=true(size(dentro)); end
    [total,orden]=sort(sum(x(:,usar),2),'descend');
    d=x(orden(1),:)-x(orden(2),:);
    a=filas.Algoritmo(orden(1)); b=filas.Algoritmo(orden(2));
    [maximo,j]=max(d.*dentro);
    texto=sprintf('%s tarda %.2f s más que %s. ',a,total(1)-total(2),b);
    if maximo>0
        texto=texto+etiquetas(j)+sprintf(' aporta %+.2f s. ',maximo);
        switch campos{j}
            case 'Descomposicion'
                if filas.Tipo_Magnificacion(1)=="Movimiento"
                    motivo="PVM extrae bandas orientadas dos veces. EVM separa Y, I y Q. Riesz obtiene dos componentes por escala.";
                else
                    motivo="EVM reduce la señal de color. PVM separa bandas complejas y Riesz construye una pirámide por cuadro.";
                end
            case 'FiltradoTemporal'
                if ismember('Filtro_Temporal',filas.Properties.VariableNames) && any(startsWith(string(filas.Filtro_Temporal),"Común"))
                    motivo=strjoin(string(filas.Algoritmo)+" usa "+erase(string(filas.Filtro_Temporal),"Común · "),". ")+".";
                elseif filas.Tipo_Magnificacion(1)=="Movimiento"
                    motivo="EVM filtra la serie completa por FFT, PVM usa FIR por banda y Riesz actualiza dos filtros por cuadro.";
                else
                    motivo="En color se usa un filtro ideal para el canal o los canales seleccionados.";
                end
            case 'Suavizado'
                motivo="PVM y Riesz suavizan la fase ponderada por amplitud. EVM carece de esta etapa.";
            case 'Reconstruccion'
                motivo="Incluye la síntesis de las bandas y la conversión final al espacio RGB.";
            otherwise
                motivo="";
        end
        texto=texto+motivo;
    else
        texto=string(texto)+"Ninguna etapa interna añade demora.";
    end
    if ~soloInternas
        texto=texto+sprintf(' Lectura, escritura y otros suman %+.2f s.',sum(d(~dentro)));
    end
    detalle=table(etiquetas(usar)',x(orden(1),usar)',x(orden(2),usar)',d(usar)', ...
        'VariableNames',{'Etapa',char(a),char(b),'Delta_s'});
end
