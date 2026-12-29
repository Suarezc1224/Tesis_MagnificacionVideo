function rutas=vmmExportarCSVPorCaso(csv)
% Separa Comparacion_VM.csv por escena y método sin reinterpretar las cifras.
    opciones=detectImportOptions(csv,'Encoding','UTF-8','Delimiter',',');
    opciones=setvartype(opciones,opciones.VariableNames,'string');
    opciones=setvaropts(opciones,opciones.VariableNames,'WhitespaceRule','preserve', ...
        'TreatAsMissing',{});
    t=readtable(csv,opciones);
    metodos=["EVM";"PVM";"Riesz"];
    escenas=unique(t.Escena,'stable');
    assert(~isempty(escenas) && ~any(ismissing(t.ID_Experimento)) && ...
        numel(unique(t.ID_Experimento))==height(t),'VMM:Registro','Faltan registros o hay ID repetidos.');
    for k=1:numel(escenas)
        caso=t(t.Escena==escenas(k),:);
        assert(~isempty(regexp(char(escenas(k)),'^[A-Za-z0-9_-]+$','once')) && ...
            isequal(sort(caso.Algoritmo),metodos) && numel(unique(caso.Video))==1 && ...
            numel(unique(caso.Comparativo))==1,'VMM:Trio', ...
            'Cada caso requiere exactamente un EVM, un PVM y un Riesz del mismo original.');
    end
    rutas=fullfile(fileparts(csv),'Casos',t.Escena,t.Escena+"_"+t.Algoritmo+".csv");
    assert(numel(unique(lower(rutas)))==height(t),'VMM:Ruta','Coinciden nombres de archivo.');
    existentes=isfile(rutas);
    for i=find(existentes)'
        assert(isequaln(readtable(rutas(i),opciones),t(i,:)), ...
            'VMM:Existe','El CSV %s pertenece a otra medición. No se modificó.',rutas(i));
    end
    for i=find(~existentes)'
        carpeta=fileparts(rutas(i));
        if ~isfolder(carpeta), mkdir(carpeta); end
        writetable(t(i,:),rutas(i),'Encoding','UTF-8','QuoteStrings','minimal');
    end
end
