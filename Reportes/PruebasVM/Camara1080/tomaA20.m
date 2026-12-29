function tomaA20(id)
% La cola asigna un TEMP privado por toma antes de iniciar MATLAB.
    scratch=java.io.File(tempdir);
    assert(strcmpi(char(scratch.getCanonicalPath()),getenv('TEMP')) && ...
        contains(getenv('TEMP'),['VM20_' id '_']),'Temporal inesperado.');
    ruta=fullfile(pwd,'Data','resultados','Camara1080_a20',id);
    f=jsondecode(fileread(fullfile(pwd,'Data','resultados','CamaraPropia',id,'plan.json')));
    assert(strcmp(id,f.id) && ~strcmp(id,'C0075'));
    control=readtable(fullfile(pwd,'Data','resultados','Camara1080','equivalencia.csv'));
    assert(height(control)==6 && all(control.rmsRGB8<=.25));
    for m={'EVM','Riesz','PVM'}
        nombre=fullfile(ruta,m{1});
        if ~isfile([nombre '_lectura.json'])
            lote1080(m{1},{id},20);
            medir1080({id},20);
        end
        meta=jsondecode(fileread([nombre '.json']));
        r=jsondecode(fileread([nombre '_lectura.json']));
        assert(isfile([nombre '.mp4']) && meta.alpha==20 && meta.fs==f.fs && meta.f0==f.f0);
        assert(isequal(meta.banda,f.banda) && meta.wiener==0 && strcmp(meta.fuente,f.archivo));
        assert(r.ancho==1920 && r.alto==1080 && r.cuadros==f.n && abs(r.fps-meta.fpsFuente)<.1);
        assert(isempty(dir(fullfile(tempdir,'*.vmrgb'))) && isempty(dir(fullfile(tempdir,'tp*.mp4'))), ...
            'Restos de procesamiento en el TEMP privado.');
        fprintf('%s %s %s TEMP sin pilas ni video. %.2f GB libres.\n',char(datetime('now')),id,m{1}, ...
            double(scratch.getUsableSpace())/1e9);
    end
    if ~isfile(fullfile(ruta,'perfiles.csv')), perfilC0075(id); end
    fprintf('%s %s terna y perfiles completos.\n',char(datetime('now')),id);
end
