function procesarCamara(modo)
    if nargin<1, modo=0; end
    origen=path;
    salir=onCleanup(@() path(origen));
    addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'));
    configurar_vm('EVM');
    which amplify_spatial_lpyr_temporal_ideal -all
    which phaseAmplify -all
    which rieszMagnifyVideo -all
    which vmmPreprocesarISO -all
    d=fullfile(pwd,'Data','resultados','CamaraPropia');
    a=readtable(fullfile(d,'mp4.csv'),'TextType','string');
    lectura=jsondecode(fileread(fullfile(d,'lectura.json')));
    indices=[14 8 16 17 10 11 13 15 1:7 9 12];
    if modo==2
        indices=find(a.archivo=="C0093.MP4");
    elseif modo==1
        indices=[];
        for plan=dir(fullfile(d,'*','plan.json'))'
            r=jsondecode(fileread(fullfile(plan.folder,plan.name)));
            if r.sigma==0 && r.luzNativa>=10 && r.luzNativa<=80 && r.ruidoNativo/r.luzNativa>=.05
                indices(end+1)=find(a.archivo==string(r.archivo));
            end
        end
    end
    errores=0;
    for i=indices
        assert(strcmp(lectura(i).archivo,a.archivo(i)) && lectura(i).n==a.n_mp4(i));
        try
            ejecutar(a(i,:),d,modo);
        catch ex
            errores=errores+1;
            fprintf(2,'%s %s\n',a.archivo(i),getReport(ex,'extended','hyperlinks','off'));
        end
    end
    assert(errores==0,'Hay tomas incompletas. Consultar los mensajes anteriores.')
end

function ejecutar(a,d,modo)
    fprintf('%s inicio %s\n',char(datetime('now')),a.archivo);
    ticToma=tic;
    [f,rgb,s,plantilla]=prepararCamara(a);
    f.segPreparacion=toc(ticToma);
    destino=fullfile(d,f.id);
    if ~isfolder(destino), mkdir(destino); end
    plan=fullfile(destino,'plan.json');
    if ~isfile(plan)
        guardar(plan,f);
    else
        antes=jsondecode(fileread(plan));
        assert(antes.n==f.n && antes.f0==f.f0 && antes.sigma==f.sigma && isequal(antes.regiones,f.regiones));
    end
    if modo~=0
        previo=readtable(fullfile(destino,'Entrada.csv'));
        assert(max(abs(previo.x-s.x))<1e-9 && max(abs(previo.refX-s.refX))<1e-9)
        if modo==2
            f.f0=2*f.fs/(f.fin-f.inicio+1);
            f.banda=[max(f.fs/f.n,f.f0-2*f.fs/f.n),f.f0+2*f.fs/f.n];
            f.criterio='Banda baja exploratoria';
            extra=fullfile(destino,'planB.json');
        else
            f.sigma=min(5,max(1,round(f.ruido*2)/2));
            f.criterio='Ruido relativo exploratorio';
            extra=fullfile(destino,'planW.json');
        end
        if ~isfile(extra), guardar(extra,f); end
    end
    fprintf('%s pico %.3f banda %.3f a %.3f, ruido %.3f, sigma %.2f\n',f.id,f.f0,f.banda,f.ruidoNativo,f.sigma);
    tmp=tempname; mkdir(tmp);
    retirar=onCleanup(@() rmdir(tmp,'s'));
    base=fullfile(tmp,'i.avi');
    escribir(base,rgb,f.fps);
    if ~isfile(fullfile(destino,'Entrada.csv')), writetable(s,fullfile(destino,'Entrada.csv')); end
    clear rgb
    for paso=double(modo==1):double(f.sigma>0)
        prefijo=''; entrada=base; pre=0;
        if modo==2, prefijo='B_'; end
        if paso
            prefijo='W_';
            ticPre=tic;
            [entrada,vida,op]=vmmPreprocesarISO(base,tmp,f.sigma);
            pre=toc(ticPre);
            assert(~op.temporal)
            if ~isfile(fullfile(destino,'W_Entrada.csv'))
                writetable(medir(entrada,f,plantilla),fullfile(destino,'W_Entrada.csv'));
            end
        end
        for m={'EVM','PVM','Riesz'}
            metodo=m{1};
            nombre=fullfile(destino,[prefijo metodo]);
            if isfile([nombre '.json']), continue; end
            assert(~isfile([nombre '.avi']) && ~isfile([nombre '.csv']));
            configurar_vm(metodo);
            t=tic;
            switch metodo
                case 'EVM'
                    ruta=amplify_spatial_lpyr_temporal_ideal(entrada,tmp,f.alpha,16, ...
                        f.banda(1),f.banda(2),f.fs,0,[],0,.01,@(~) [],struct('MemoriaMB',4));
                case 'PVM'
                    p=phaseAmplify(entrada,f.alpha,f.banda(1),f.banda(2),f.fs,tmp, ...
                        'sigma',3,'pyrType','octave','scaleVideo',1,'temporalFilter',@FIRWindowBP,'MemoriaMB',Inf);
                    ruta=fullfile(tmp,p);
                case 'Riesz'
                    ruta=fullfile(tmp,'r.avi');
                    rieszMagnifyVideo(entrada,ruta,f.alpha,f.banda(1),f.banda(2), ...
                        'SamplingRate',f.fs,'Sigma',2,'Verbose',false);
            end
            tiempo=toc(t);
            [datos,fps]=medir(ruta,f,plantilla);
            info=struct('fuente',f.archivo,'configuracion','plan.json','metodo',metodo,'wiener',paso*f.sigma, ...
                'segundos',tiempo,'preSegundos',pre,'fpsSalida',fps,'fs',f.fs,'banda',f.banda,'alpha',f.alpha, ...
                'contentHeight',128,'contentWidth',128,'cuadros',height(datos),'calidadMJPEG',95);
            movefile(ruta,[nombre '.avi']);
            if modo==1, info.configuracion='planW.json'; end
            if modo==2, info.configuracion='planB.json'; end
            writetable(datos,[nombre '.csv']);
            guardar([nombre '.json'],info);
            fprintf('%s %s %s%s %d cuadros %.1f s\n',char(datetime('now')),f.id,prefijo,metodo,height(datos),tiempo);
        end
    end
    clear vida
end

function guardar(p,f)
    h=fopen(p,'w','n','UTF-8'); assert(h>0);
    salir=onCleanup(@() fclose(h));
    fprintf(h,'%s',jsonencode(f,'PrettyPrint',true));
end

function escribir(p,rgb,fps)
    w=VideoWriter(p,'Uncompressed AVI'); w.FrameRate=fps; open(w);
    fin=onCleanup(@() close(w));
    writeVideo(w,rgb);
end

function [s,fps]=medir(p,f,plantilla)
    v=VideoReader(p); fps=v.FrameRate;
    assert(v.Width==128 && v.Height==128 && abs(fps-f.fps)<.01)
    rgb=zeros(128,128,3,f.n,'uint8');
    k=0;
    while hasFrame(v), k=k+1; rgb(:,:,:,k)=readFrame(v); end
    assert(k==f.n,'Recuento de salida distinto del original')
    s=senalCamara(rgb,f,plantilla);
end

