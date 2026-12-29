function lote1080(metodo,ids,alpha)
% Desde la raíz. Una salida por transacción, con lectura de MP4 original.
    metodo=validatestring(metodo,{'EVM','PVM','Riesz'});
    inicial=path; restaurar=onCleanup(@() path(inicial));
    addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'));
    configurar_vm(metodo);
    which rieszMagnifyVideo -all
    which phaseAmplify -all
    which amplify_spatial_lpyr_temporal_ideal -all
    d=fullfile(pwd,'Data','resultados','Camara1080');
    if nargin<3, alpha=4; end
    if alpha~=4
        assert(alpha==20 && iscell(ids) && isscalar(ids))
        d=[d '_a20'];
    end
    if ~isfolder(d), mkdir(d); end
    if nargin<2
        ids={'C0075','C0070','C0077','C0078','C0093','C0094','C0086','C0090', ...
             'M75','M77','M78','M86','M90','M93','M94','C0075T','C0078T'};
    end
    for j=1:numel(ids)
        id=ids{j};
        carpeta=fullfile(d,id);
        if ~isfolder(carpeta), mkdir(carpeta); end
        nombre=fullfile(carpeta,metodo);
        if isfile([nombre '.json']) && isfile([nombre '.mp4']), continue; end
        f=jsondecode(fileread(fullfile('Data','resultados','CamaraPropia',id,'plan.json')));
        assert(strcmp(id,f.id) && f.alpha==4 && f.banda(2)<f.fs/2)
        f.alpha=alpha;
        fase(nombre,'inicio',0,f.n);
        try
            procesar(f,nombre,metodo);
        catch ex
            fase(nombre,getReport(ex,'extended','hyperlinks','off'),0,f.n);
            rethrow(ex)
        end
    end
end

function procesar(f,nombre,m)
    fuente=fullfile(pwd,'Data','Originales','CamaraPropia',f.archivo);
    libre=double(java.io.File(tempdir).getUsableSpace());
    assert(libre>1.5e9,'Menos de 1,5 GB disponibles para la salida.');
    temporal=[tempname '.mp4'];
    destino=[nombre '.mp4'];
    assert(~isfile(destino) && ~isfile([nombre '.json']),'Existe una salida parcial. Revisar antes de reanudar.');
    a=VideoReader(fuente);
    assert(a.Height==1080 && a.Width==1920 && abs(a.FrameRate-f.fps)<.2)
    fps=a.FrameRate; clear a
    avance=@(x,msg) reportar(nombre,x,msg,f.n);
    t=tic;
    switch m
        case 'Riesz'
            info=rieszMagnifyVideo(fuente,temporal,f.alpha,f.banda(1),f.banda(2), ...
                'SamplingRate',f.fs,'Sigma',2,'ProgressFcn',avance,'Verbose',false);
            assert(info.frames==f.n);
            bloque='Riesz Butterworth, estado continuo de un cuadro, sigma 2';
        case 'EVM'
            bloque=evm1080(fuente,temporal,f,avance);
        case 'PVM'
            bloque=pvm1080(fuente,temporal,f,avance);
    end
    segundos=toc(t);
    v=VideoReader(temporal);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-fps)<.1);
    r=struct('fuente',f.archivo,'id',f.id,'metodo',m,'fs',f.fs,'banda',f.banda,'f0',f.f0, ...
        'alpha',f.alpha,'bloque',bloque,'wiener',0,'calidadMPEG4',95,'fpsFuente',fps, ...
        'fpsSalida',v.FrameRate,'cuadrosPrevistos',f.n,'contentWidth',v.Width,'contentHeight',v.Height, ...
        'segundos',segundos,'matlab',version,'bytesLibresInicio',libre);
    clear v
    movefile(temporal,destino);
    h=fopen([nombre '.json'],'w','n','UTF-8'); assert(h>0);
    fprintf(h,'%s',jsonencode(r,'PrettyPrint',true)); fclose(h);
    fase(nombre,'MP4 cerrado',f.n,f.n);
end

function reportar(nombre,x,msg,n)
    persistent anterior txt
    k=round(x*n);
    if isempty(anterior) || abs(k-anterior)>=25 || k==n || ~strcmp(msg,txt)
        fase(nombre,msg,k,n); anterior=k; txt=msg;
    end
end

function fase(nombre,etapa,k,n)
    h=fopen([nombre '.log'],'a','n','UTF-8');
    fprintf(h,'%s %d/%d %s\n',char(datetime('now')),k,n,etapa); fclose(h);
    fprintf('%s %s %d/%d %s\n',char(datetime('now')),nombre,k,n,etapa);
end
