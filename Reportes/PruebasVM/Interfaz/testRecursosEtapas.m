function testRecursosEtapas(t,destino)
% Verifica los contadores contra los totales y las vistas larga y JSON.
    [formatos,campos,largos]=vmmCamposRecursos();
    nombres=vmmNombresEtapas();
    vertical=vmmTablaEtapas(t);
    assert(height(vertical)==240 && all(t.Complemento=="No") && ...
        all(t.Nombre_Complemento=="Ninguno") && all(t.Visitas_Complemento==0));
    archivo=fullfile(destino,'Resultados_Evaluacion','Recursos_por_etapa.csv');
    original=readtable(archivo,'TextType','string','Encoding','UTF-8');
    assert(isequal(original.ID_Experimento,vertical.ID_Experimento) && ...
        isequal(original.Etapa,vertical.Etapa) && ...
        isequaln(original{:,largos},vertical{:,largos}));
    assert(all(isfinite(t.Tiempo_Muestreo_s) & t.Tiempo_Muestreo_s>=0 & ...
        t.Tiempo_Muestreo_s<t.Tiempo_Procesamiento_s));
    for i=1:height(t)
        r=t(i,:);
        e=vertical(vertical.ID_Experimento==r.ID_Experimento,:);
        v=e.Visitas>0;
        assert(isequal(e.Etapa,string(nombres(:))) && all(e.Visitas>=0) && ...
            all(fix(e.Visitas)==e.Visitas) && isequal(v,e.Segundos>0));
        assert(all(isnan(e{~v,largos(1:5)}),'all') && all(e.Muestras_RAM(~v)==0));
        assert(all(isfinite(e{v,largos}),'all') && all(e.Tiempo_CPU_s(v)>=0) && ...
            all(e.Muestras_RAM(v)>=2*e.Visitas(v)) && ...
            all(e.RAM_Maxima_MiB(v)>=e.RAM_PrimeraEntrada_MiB(v)) && ...
            all(e.RAM_PrimeraEntrada_MiB(v)>0 & e.RAM_AumentoMaximoVisita_MiB(v)>=0));
        assert(abs(sum(e.Tiempo_CPU_s(v))-r.Tiempo_CPU_s)<1e-7);
        pct=100*e.Tiempo_CPU_s(v)./(r.Procesadores_Logicos*e.Segundos(v));
        assert(all(abs(pct-e.CPU_Promedio_pct(v))<1e-6));
        assert(abs(max(e.RAM_Maxima_MiB(v))-r.RAM_Maxima_MiB)<1e-7 && ...
            abs(e.RAM_PrimeraEntrada_MiB(e.Etapa=="Otros")-r.RAM_Inicial_MiB)<1e-7 && ...
            sum(e.Muestras_RAM)-sum(e.Visitas)+1==r.Muestras_RAM);
        m=jsondecode(fileread(fullfile(destino,r.Metadatos)));
        assert(abs(m.samplingSeconds-r.Tiempo_Muestreo_s)<1e-7 && ...
            abs(m.cpuSeconds-r.Tiempo_CPU_s)<1e-7 && m.ramSamples==r.Muestras_RAM);
        for k=1:numel(nombres)
            datos=m.stageResources.(nombres{k});
            for j=1:numel(campos)
                valor=datos.(campos{j});
                if isempty(valor), valor=NaN; end
                esperado=r.(sprintf(formatos{j},nombres{k}));
                assert((isnan(valor) && isnan(esperado)) || abs(valor-esperado)<1e-6, ...
                    'Discrepancia en %s, %s, %s.',r.ID_Experimento,nombres{k},campos{j});
            end
        end
    end
    fprintf('RECURSOS_OK %d etapas, %d ejecutadas y %d ausentes.\n', ...
        height(vertical),nnz(vertical.Ejecutada),nnz(~vertical.Ejecutada));
end
