function testComparacionVM()
% Verificación de lectura de la entrega. No magnifica ni modifica los videos.
    raiz=fileparts(fileparts(fileparts(fileparts(mfilename('fullpath')))));
    for lote=["Mediciones3","Mediciones2","Mediciones1"]
        destino=fullfile(raiz,'Data',char(lote),'AlgorritmoVM');
        if isfile(fullfile(destino,'Comparacion_VM.csv')), break; end
    end
    csv=fullfile(destino,'Comparacion_VM.csv');
    t=readtable(csv,'TextType','string','Encoding','UTF-8');
    assert(height(t)==24 && numel(unique(t.ID_Experimento))==24 && ...
        numel(unique(t.Video))==8 && all(t.Complemento=="No") && ...
        all(t.Numero_Cuadros==t.Cuadros_Entrada) && sum(t.Numero_Cuadros)==6900);
    assert(all(isfile(fullfile(raiz,t.Video))) && all(isfile(fullfile(destino,t.Comparativo))));
    rutas=fullfile(destino,'Casos',t.Escena,t.Escena+"_"+t.Algoritmo+".csv");
    assert(numel(dir(fullfile(destino,'Casos','*','*.csv')))==24 && all(isfile(rutas)));
    for i=1:height(t)
        individual=readtable(rutas(i),'TextType','string','Encoding','UTF-8');
        assert(isequaln(individual,t(i,:)),'Revisar la fila del archivo %s.',rutas(i));
    end
    disp('24 CSV individuales cotejados con el consolidado.');
    nombres=vmmNombresEtapas();
    segundos=t{:,strcat('Tiempo_',nombres,'_s')};
    porcentajes=t{:,strcat('Porcentaje_',nombres)};
    delta=t{:,strcat('Delta_',nombres,'_s')};
    total=t.Tiempo_Procesamiento_s;
    assert(all(abs(sum(segundos,2)-total)<1e-7) && ...
        all(abs(100*segundos./total-porcentajes)<1e-7,'all') && ...
        all(abs(sum(delta,2)-t.Diferencia_total_s)<1e-7));
    assert(all(abs(t.Numero_Cuadros./total-t.FPS_Procesamiento)<1e-7) && ...
        all(abs(t.Factor_R-total./t.Duracion_Video_s)<1e-7) && ...
        all(t.Muestras_RAM>=2 & t.RAM_Inicial_MiB>0 & t.RAM_Incremental_MiB>=0) && ...
        all(abs(t.RAM_Maxima_MiB-t.RAM_Inicial_MiB-t.RAM_Incremental_MiB)<1e-7) && ...
        all(t.Tiempo_CPU_s>0 & t.Procesadores_Logicos>0) && ...
        all(abs(100*t.Tiempo_CPU_s./(total.*t.Procesadores_Logicos)-t.CPU_Promedio_pct)<1e-7));
    for i=1:height(t)
        [~,etiqueta]=vmmBatchClass(total(i),t.Duracion_Video_s(i),t.Cuadros_Entrada(i),t.Numero_Cuadros(i));
        assert(t.Clasificacion_Operativa(i)==string(etiqueta));
    end
    r=resumir_rendimiento(csv);
    assert(height(r)==24 && all(r.Ejecuciones==1) && all(isnan(r.Tiempo_Procesamiento_s_DE)));
    for escena=unique(t.Escena)'
        a=t(t.Escena==escena,:);
        [~,m]=min(a.Tiempo_Procesamiento_s);
        assert(all(a.Referencia==a.Algoritmo(m)));
        g=find(r.Video==a.Video(1));
        for par=nchoosek(1:3,2)'
            [d,s]=comparar_etapas(r,g(par(1)),g(par(2)));
            assert(abs(sum(d.Diferencia_A_menos_B_s)-s)<1e-7);
            [v,~]=vmmContrasteVM(a,r.Algoritmo(g(par)),false);
            assert(abs(sum(v.Delta_s)-abs(s))<1e-7);
            [v,~]=vmmContrasteVM(a,r.Algoritmo(g(par)),true);
            assert(abs(sum(v.Delta_s)-abs(sum(d.Diferencia_A_menos_B_s(d.Interna))))<1e-7);
        end
    end
    disp('Costos y 48 contrastes correctos.');
    fig=iniciar_vm('comparar','off');
    limpiar=onCleanup(@() delete(fig));
    buscar=@(etiqueta) findobj(fig,'Tag',etiqueta);
    lista=buscar('EscenaVM'); par=buscar('ParejaVM'); modo=buscar('AlcanceVM');
    video=buscar('MosaicoVM'); deslizador=buscar('CuadroVM'); boton=buscar('ReproducirVM');
    assert(numel(lista.Items)==8 && ~isempty(video.ImageSource),'No se cargó el montaje inicial.');
    for i=1:8
        lista.Value=lista.ItemsData{i}; feval(lista.ValueChangedFcn,lista,[]);
        assert(~isempty(video.ImageSource) && size(buscar('CostosVM').Data,1)==3);
        if ismember('Visitas_Otros',t.Properties.VariableNames)
            etapa=buscar('EtapaCostoVM');
            for j=[1:10 0]
                etapa.Value=j; feval(etapa.ValueChangedFcn,etapa,[]);
                if j==0, continue; end
                c=buscar('CostosVM').Data;
                assert(isequal(cell2mat(c(:,10)),t.(['Visitas_' nombres{j}])(t.Escena==string(lista.Value))));
                if j==7, assert(all(strcmp(c(:,5),'—'))); end
            end
        end
        par.Value=1+mod(i,3); modo.Value=1+mod(i,2); feval(par.ValueChangedFcn,par,[]);
        assert(strlength(buscar('ExplicacionVM').Text)>10);
        deslizador.Value=12; feval(deslizador.ValueChangedFcn,deslizador,[]);
    end
    feval(boton.ButtonPushedFcn,boton,[]); pause(1.25);
    feval(boton.ButtonPushedFcn,boton,[]);
    assert(deslizador.Value>12);
    clear limpiar
    individual=gui_comparacion_vm('off',rutas(2));
    cerrar=onCleanup(@() delete(individual));
    selector=findobj(individual,'Tag','EscenaVM');
    assert(numel(selector.Items)==1 && string(selector.Value)==t.Escena(2) && ...
        ~isempty(findobj(individual,'Tag','MosaicoVM').ImageSource) && ...
        size(findobj(individual,'Tag','CostosVM').Data,1)==3, ...
        'Abrir una ejecución debe recuperar el trío y el montaje de la escena.');
    disp('Selector, costos, gráfica, reproducción, pausa y búsqueda correctos.');
end
