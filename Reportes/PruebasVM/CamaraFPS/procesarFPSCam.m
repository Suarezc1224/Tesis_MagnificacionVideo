function procesarFPSCam(id)
    scratch=java.io.File(tempdir);
    assert(strcmpi(char(scratch.getCanonicalPath()),getenv('TEMP')) && contains(tempdir,['VMfps_' id '_']))
    try
        proceso=System.Diagnostics.Process.GetCurrentProcess();
        proceso.PriorityClass=System.Diagnostics.ProcessPriorityClass.High;
        fprintf('Prioridad MATLAB %s, PID %d\n',char(proceso.PriorityClass.ToString()),proceso.Id)
    catch ex
        fprintf('Prioridad asignada por Windows. %s\n',ex.message)
    end
    try
        maxNumCompThreads(str2double(getenv('NUMBER_OF_PROCESSORS')));
    catch ex
        fprintf('Se conserva el ajuste automático de MATLAB. %s\n',ex.message)
    end
    fprintf('Máximo de hilos de cálculo %d\n',maxNumCompThreads)
    addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'),fullfile(pwd,'Reportes','PruebasVM','Camara1080'))
    configurar_vm('EVM')
    which evm1080 -all
    which pvm1080 -all
    which rieszMagnifyVideo -all
    which vmPilaRGB -all
    base=fullfile(pwd,'Data','ComparacionFPS','CamaraPropia');
    d=fullfile(base,id);
    if ~isfolder(d), mkdir(d); end
    f=jsondecode(fileread(fullfile('Data','resultados','CamaraPropia',id,'plan.json')));
    assert(strcmp(f.id,id))
    [archivos,planes]=entradasCam(f,d);
    for i=1:numel(planes)
        p=planes{i};
        assert(p.banda(1)<p.f0 && p.f0<p.banda(2) && p.banda(2)<p.fs/2)
        folder=fullfile(d,p.rama);
        if ~isfolder(folder), mkdir(folder); end
        procesarUno(p,archivos{i},folder,'Entrada',0)
    end
    for a=[5 10 20]
        for i=1:numel(planes)
            p=planes{i}; folder=fullfile(d,p.rama);
            for metodo={'EVM','Riesz','PVM'}
                if isfile(fullfile(base,'PAUSA')), return; end
                procesarUno(p,archivos{i},folder,metodo{1},a)
                assert(isempty(dir(fullfile(tempdir,'*.vmrgb'))),'Pila pendiente en TEMP')
            end
        end
        if isfile(fullfile(base,'PAUSA')), return; end
        montarCam(archivos,planes,a,d)
    end
end

function procesarUno(f,fuente,folder,m,a)
    entrada=strcmp(m,'Entrada');
    nombre=sprintf('%s_%d',m,a);
    carpeta=fullfile(folder,nombre);
    if isfile(fullfile(carpeta,'datos.json'))
        if ~entrada, assert(isfile(fullfile(carpeta,'video.mp4'))); end
        return
    end
    assert(~isfolder(carpeta))
    fprintf('%s %s %s %s\n',char(datetime('now')),f.id,f.rama,nombre)
    tmp=tempname; mkdir(tmp)
    f.alpha=a; f.metodo=m; f.matlab=version; f.libre=double(java.io.File(tempdir).getUsableSpace());
    f.hilosMaximos=maxNumCompThreads;
    f.sigma=0; f.reserva=11e9;
    assert(f.libre>10e9,'Espacio insuficiente para una salida')
    roi=f.recorte(1:2)'+8*(f.regiones(:,1:2)-1);
    if entrada
        ref=[]; destino=fuente;
    else
        info=jsondecode(fileread(fullfile(folder,'Entrada_0','datos.json')));
        ref=info.ref(:)';
        destino=fullfile(tmp,'video.mp4');
        configurar_vm(m);
        datos=zeros(f.n,153); t=0; tick=-1;
        params=f; params.medirRGB=@observar;
        reloj=tic;
        switch m
            case 'EVM'
                f.motor=evm1080(fuente,destino,params,@avance);
            case 'PVM'
                f.motor=pvm1080(fuente,destino,params,@avance);
            case 'Riesz'
                r=rieszMagnifyVideo(fuente,destino,a,f.banda(1),f.banda(2), ...
                    'SamplingRate',f.fs,'Sigma',2,'ProgressFcn',@avance,'Verbose',false,'FrameObserver',@observar);
                assert(r.frames==f.n); f.motor=struct('sigma',2,'niveles',r.levels);
        end
        f.segundos=toc(reloj);
        assert(t==f.n)
        f.antes=alinear(datos,ref);
    end
    v=VideoReader(destino);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-f.fps)<.2);
    datos=zeros(f.n,153); t=0;
    for k=1:f.n, observar(readFrame(v)); end
    assert(~hasFrame(v))
    f.fpsLeidos=v.FrameRate; clear v
    if entrada, ref=mean(datos(:,21:132),1); f.ref=ref; end
    f.leido=alinear(datos,ref);
    h=fopen(fullfile(tmp,'datos.json'),'w','n','UTF-8'); assert(h>0)
    fprintf(h,'%s',jsonencode(f)); assert(fclose(h)==0)
    movefile(tmp,carpeta);
    fprintf('%s %s %s comprobado, %d cuadros\n',char(datetime('now')),f.rama,nombre,t)

    function observar(im)
        t=t+1;
        z=mean(double(im(roi(1,2)+(60:171),roi(1,1)+(0:151),:)),1);
        pared=double(im(roi(3,2)+(0:7:8*f.regiones(3,4)-1),roi(3,1)+(0:7:8*f.regiones(3,3)-1),:));
        datos(t,:)=[.299*z(:,:,1)+.587*z(:,:,2)+.114*z(:,:,3), ...
            mean(reshape(pared,[],3),1)*[.299;.587;.114]];
    end
    function avance(x,msg)
        if floor(x*20)>tick
            tick=floor(x*20);
            fprintf('%s %s %3.0f%% %s\n',char(datetime('now')),nombre,100*x,msg)
        end
    end
end

function s=alinear(datos,ref)
    ix=21:132; pasos=-18:18; n=size(datos,1);
    ref=ref-mean(ref); coste=zeros(n,numel(pasos));
    for j=1:numel(pasos)
        z=datos(:,ix+pasos(j));
        coste(:,j)=mean((z-mean(z,2)-ref).^2,2);
    end
    [~,k]=min(coste,[],2);
    x=zeros(n,1); residuo=x;
    for t=1:n
        j=k(t); x(t)=pasos(j);
        if j>1 && j<numel(pasos)
            c=coste(t,j-1:j+1);
            x(t)=x(t)+.5*(c(1)-c(3))/max(eps,c(1)+c(3)-2*c(2));
        end
        z=interp1(1:152,datos(t,1:152),ix+x(t),'linear');
        residuo(t)=sqrt(mean((z-mean(z)-ref).^2));
    end
    s=struct('x',x,'error',residuo,'pared',datos(:,153));
end
