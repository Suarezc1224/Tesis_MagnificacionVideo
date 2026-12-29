function vmmGuardarVideo(destino,fuente,previa,temporal,etiqueta,parametros,evaluacion,progreso)
% Mismo guardado definitivo para el procesador interactivo y el lote.
    if nargin<8, progreso=[]; end
    destino=char(destino);
    [carpeta,base]=fileparts(destino);
    assert(~isfile(destino) && ~isfile(fullfile(carpeta,[base '.json'])), ...
        'VMM:Existe','Ya existe el resultado o su ficha para %s.',destino);
    writeLabeledVideo(previa,temporal,strrep(etiqueta,'_',' | '),progreso);
    [ok,mensaje]=movefile(temporal,destino);
    assert(ok,'GUI:MoveOutput','No se pudo guardar el resultado. %s',mensaje);
    vmmWriteResultMetadata(destino,fuente,previa,parametros, ...
        evaluacion.processingSeconds,etiqueta,evaluacion);
end
