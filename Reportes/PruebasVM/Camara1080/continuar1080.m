function continuar1080(python)
% Ejecutar una sola vez desde la raíz, sin otro motor de esta corrida en curso.
    ruta=fullfile(pwd,'Data','resultados','Camara1080');
    if ~isfolder(ruta), mkdir(ruta); end
    assert(isfile(python) && ~contains(python,'"'));
    programa=fullfile(fileparts(mfilename('fullpath')),'evaluar1080.py');
    orden=sprintf('"%s" -B "%s"',python,programa);
    ids={'C0077','C0075','C0078','C0093','C0094','C0090','C0070','C0086', ...
        'M75','M77','M78','M86','M90','M93','M94','C0075T','C0078T'};
    validarBloques1080();
    fallos={};
    % Medir primero todos los videos que dejó la pasada secuencial de Riesz.
    for i=1:numel(ids)
        id=ids{i};
        if isfile(fullfile(ruta,id,'Riesz.json')) && ~isfile(fullfile(ruta,id,'Riesz_lectura.json'))
            medir1080({id}); informe(orden);
        end
    end
    % Terminar primero los motores sin grandes pilas temporales.
    for m={'EVM','Riesz','PVM'}
        metodo=m{1};
        for i=1:numel(ids)
            id=ids{i};
            if isfile(fullfile(ruta,id,[metodo '_lectura.json'])), continue; end
            try
                lote1080(metodo,{id});
                medir1080({id});
                informe(orden);
            catch ex
                mensaje=getReport(ex,'extended','hyperlinks','off');
                fprintf(2,'%s %s %s\n',id,metodo,mensaje);
                fallos{end+1}=sprintf('%s/%s',id,metodo);
                if double(java.io.File(tempdir).getUsableSpace())<1.5e9
                    error('1080p: queda menos de 1,5 GB. Salidas ya cerradas conservadas.');
                end
            end
        end
    end
    informe([orden ' --final']);
    if ~isempty(fallos), disp(fallos); end
end

function informe(orden)
    [estado,texto]=system(orden);
    fprintf('%s\n',texto);
    assert(estado==0,'Fallo al actualizar las medidas.');
end
