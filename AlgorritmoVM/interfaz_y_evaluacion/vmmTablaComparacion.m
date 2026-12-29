function t=vmmTablaComparacion(f,t,archivo)
% Conserva las columnas del registro y añade el contraste contra el mínimo.
    [etapas,internas]=vmmNombresEtapas();
    campos=strcat('Tiempo_',etapas,'_s');
    dentro=ismember(etapas,internas);
    x=t{:,campos};
    total=t.Tiempo_Procesamiento_s;
    assert(isequal(t.Algoritmo,["EVM";"PVM";"Riesz"]) && ...
        all(t.Video==f.Video & t.Complemento=="No" & t.Tipo_Magnificacion==f.Magnificacion) && ...
        all(t.Numero_Cuadros==f.Cuadros & t.Cuadros_Entrada==f.Cuadros) && ...
        all(t.FPS_Entrada==f.FPS & t.Resolucion==f.Resolucion) && ...
        all(t.Equipo==t.Equipo(1) & t.Version_MATLAB==t.Version_MATLAB(1)) && ...
        all(isfinite(x) & x>=0,'all') && all(abs(sum(x,2)-total)<1e-7), ...
        'VMM:Incompatible','Faltan métodos, cuadros o tiempos comparables en %s.',f.Escena);
    t.AVI=[];
    % En la entrega de la tesis se identifica la fuente respecto a la raíz.
    raiz=[fileparts(fileparts(fileparts(mfilename('fullpath')))) filesep];
    if startsWith(t.Video(1),raiz)
        t.Video=replace(extractAfter(t.Video,strlength(raiz)),filesep,'/');
    end
    t=[t f(ones(3,1),{'Escena','Descripcion','Alfa','Desde_Hz','Hasta_Hz'})];
    t.Comparativo=repmat(string(archivo),3,1);
    t.Base_temporal=repmat("Reproducción del clip preparado",3,1);
    if f.Escena=="O04" && f.Descripcion=="Motor"
        t.Observaciones=t.Observaciones+" R referido a 10 s de reproducción a 25 fps. Captura física sin verificar.";
    end
    t.Calculo_interno_s=sum(x(:,dentro),2);
    t.Lectura_escritura_otros_s=sum(x(:,~dentro),2);
    [minimo,ref]=min(total);
    t.Referencia=repmat(t.Algoritmo(ref),3,1);
    t.Diferencia_total_s=total-minimo;
    delta=x-x(ref,:);
    [valor,idx]=max(delta(:,dentro),[],2);
    etiquetas=string(internas);
    t.Mayor_aporte_interno=reshape(etiquetas(idx),[],1);
    t.Mayor_aporte_interno(valor<=0)="Ninguno";
    t.Mayor_aporte_interno(ref)="Referencia";
    t.Aporte_interno_s=max(0,valor);
    t=[t array2table(delta,'VariableNames',strcat('Delta_',etapas,'_s'))];
end
