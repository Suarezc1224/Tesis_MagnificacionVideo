function csv=vmmExportarComparacion(fichas,trabajo,destino,avisar,encuesta)
% Consolida una fila por método con la tabla y el montaje de cada escena.
    if nargin<4 || isempty(avisar), avisar=@(mensaje) fprintf('%s\n',mensaje); end
    if nargin<5, encuesta=false; end
    csv=fullfile(destino,'Comparacion_VM.csv');
    assert(~isfile(fullfile(destino,'Ver_comparacion.html')),'VMM:Existe','La carpeta ya contiene un visor.');
    assert(~isfile(csv),'VMM:Existe','Ya existe %s. Use otra carpeta.',csv);
    assert(~any(isfolder(fullfile(destino,'Casos',fichas.Escena))), ...
        'VMM:Existe','Ya hay resultados para estas escenas. Use otra carpeta.');
    videos=fullfile(destino,'Videos');
    if ~isfolder(videos), mkdir(videos); end
    tablas=cell(height(fichas),1);
    metodos=["EVM" "PVM" "Riesz"];
    for i=1:height(fichas)
        f=fichas(i,:);
        assert(~isempty(regexp(char(f.Escena),'^[A-Za-z0-9_-]+$','once')), ...
            'VMM:Codigo','Identificador de escena no válido.');
        raiz=fullfile(trabajo,f.Escena);
        resultados=cell(3,1);
        for j=1:3
            guardado=load(fullfile(raiz,metodos(j)+".mat"),'entrada','fila');
            assert(isequaln(guardado.entrada,f),'VMM:Ficha','Cambió la ficha %s.',f.Escena);
            resultados{j}=guardado.fila;
        end
        filas=vertcat(resultados{:});
        relativo="Videos/"+f.Escena+"_Comparativo.mp4";
        salida=fullfile(destino,relativo);
        tablas{i}=vmmTablaComparacion(f,filas,relativo);
        comprobante=fullfile(raiz,'montaje.mat');
        if isfile(comprobante)
            anterior=load(comprobante,'salida','ids');
            assert(isequal(anterior.salida,salida) && isfile(salida) && ...
                isequal(anterior.ids,filas.ID_Experimento),'VMM:Reanudar','Revise el montaje previo.');
            continue
        end
        assert(~isfile(salida),'VMM:Existe','Ya existe %s.',salida);
        avisar("Montando "+f.Escena+" · "+f.Descripcion);
        temporal=[tempname(char(raiz)) '.mp4'];
        vmmMontajeComparativo(f,filas,temporal);
        movefile(temporal,salida);
        ids=filas.ID_Experimento;
        save(comprobante,'salida','ids');
        avisar("MP4 verificado · "+f.Escena);
    end
    t=vertcat(tablas{:});
    assert(numel(unique(t.ID_Experimento))==height(t),'VMM:Duplicado','ID repetido.');
    if encuesta, t=vmmDatosEncuesta(t); end
    vmmVisorVM(t,destino);
    writetable(t,csv,'Encoding','UTF-8');
    rutas=vmmExportarCSVPorCaso(csv);
    avisar(sprintf('%d CSV individuales en Casos y consolidado en %s',numel(rutas),csv));
end
