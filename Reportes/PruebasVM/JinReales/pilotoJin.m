function pilotoJin()
% Ejecutar desde la raíz. El destino nuevo evita mezclar corridas.
    raiz = fileparts(mfilename('fullpath'));
    anterior = path;
    restaurar = onCleanup(@() path(anterior));
    addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'));
    configurar_vm('EVM');
    destino = fullfile(raiz,'registro');
    assert(~isfolder(destino),'Ya existe un registro. No se sobrescribe.');
    mkdir(destino);
    fprintf('MATLAB %s. %s\n',version,which('vmmVideoISO'));
    for id = [36 42]
        ejecutarToma(fichaJin(id),destino);
    end
end

function ejecutarToma(f,destino)
    carpeta = tempname;
    mkdir(carpeta);
    retirar = onCleanup(@() rmdir(carpeta,'s'));
    entrada = fullfile(carpeta,'base.avi');
    recortar(f,entrada);
    fprintf('%s, %d cuadros. Preprocesamiento Jin.\n',f.nombre,f.n);
    [jin,vida,op] = vmmPreprocesarISO(entrada,carpeta,'Jin2025',@progreso);
    assert(isa(vida,'onCleanup') && op.temporal);
    ficha = f; ficha.jin=op; ficha.matlab=version;
    fid=fopen(fullfile(destino,[f.nombre '.json']),'w','n','UTF-8');
    fprintf(fid,'%s',jsonencode(ficha,'PrettyPrint',true));
    fclose(fid);
    archivos = {entrada,jin};
    estados = {'base','jin'};
    for familia = {'Entrada','EVM','PVM','Riesz'}
        metodo = familia{1};
        for k=1:2
            clave = [f.nombre '_' metodo '_' estados{k}];
            fprintf('%s iniciando\n',clave);
            if strcmp(metodo,'Entrada')
                ruta = archivos{k};
            else
                configurar_vm(metodo);
                ruta = magnificar(f,metodo,archivos{k},carpeta);
            end
            [datos,contraste] = medir(ruta,f);
            writetable(datos,fullfile(destino,[clave '.csv']));
            fprintf('%s verificado, contraste %.3f, ruido %.4f\n',clave,contraste, ...
                sqrt(mean(datos.varY)));
            if ~strcmp(metodo,'Entrada'), delete(ruta); end
        end
    end
    clear vida
end

function progreso(n)
    if mod(n,100)==0, fprintf('Jin, cuadro %d\n',n); end
end

function recortar(f,ruta)
    lector = VideoReader(f.fuente);
    assert(lector.FrameRate==25 && lector.Height==1080 && lector.Width==1920);
    escritor = VideoWriter(ruta,'Uncompressed AVI');
    escritor.FrameRate = lector.FrameRate;
    open(escritor);
    cerrar = onCleanup(@() close(escritor));
    n=0; r=f.recorte;
    while hasFrame(lector)
        x=readFrame(lector);
        writeVideo(escritor,x(r(2)+(0:r(4)-1),r(1)+(0:r(3)-1),:));
        n=n+1;
    end
    assert(n==f.n,'Recuento de cámara distinto del XML.');
end

function ruta = magnificar(f,metodo,entrada,carpeta)
    lo=f.banda(1); hi=f.banda(2);
    switch metodo
        case 'EVM'
            ruta=amplify_spatial_lpyr_temporal_ideal(entrada,carpeta,f.alpha,16, ...
                lo,hi,f.fs,0,[],0,.01,@(~) [],struct('MemoriaMB',8));
        case 'PVM'
            nombre=phaseAmplify(entrada,f.alpha,lo,hi,f.fs,carpeta,'sigma',3, ...
                'pyrType','octave','scaleVideo',1,'temporalFilter',@FIRWindowBP,'MemoriaMB',8);
            ruta=fullfile(carpeta,nombre);
        case 'Riesz'
            ruta=fullfile(carpeta,'riesz.avi');
            rieszMagnifyVideo(entrada,ruta,f.alpha,lo,hi,'SamplingRate',f.fs, ...
                'Sigma',2,'Verbose',false);
    end
end

function [datos,contraste] = medir(ruta,f)
    v=VideoReader(ruta);
    assert(v.FrameRate==25 && v.Width==f.recorte(3) && v.Height==f.recorte(4));
    reg={f.objeto,f.control,f.fondo};
    p=cell(1,2); recorte=zeros(f.n,1);
    ruido=zeros(f.n,prod(f.fondo(3:4)));
    n=0;
    while hasFrame(v)
        imagen=readFrame(v);
        n=n+1;
        for k=1:3
            r=reg{k};
            j=r(1)-f.recorte(1)+(1:r(3));
            i=r(2)-f.recorte(2)+(1:r(4));
            z=double(imagen(i,j,:));
            y=.299*z(:,:,1)+.587*z(:,:,2)+.114*z(:,:,3);
            if k<3
                p{k}(n,:)=reshape(mean(y,r(5)),1,[]);
                if k==1, recorte(n)=mean(y(:)<=1 | y(:)>=254); end
            else
                ruido(n,:)=y(:)';
            end
        end
    end
    assert(n==f.n,'Faltan cuadros en %s',ruta);
    usar=41:n-20;
    [obj,contraste]=perfilJin(p{1}(usar,:));
    [ref,cr]=perfilJin(p{2}(usar,:));
    fondo=ruido(usar,:);
    brillo=mean(fondo,2);
    fondo=fondo-brillo;
    varY=mean((fondo-mean(fondo,1)).^2,2);
    datos=table(usar',obj,ref,brillo,varY,recorte(usar),repmat(contraste,numel(usar),1), ...
        repmat(cr,numel(usar),1),'VariableNames',{'cuadro','obj_px','control_px', ...
        'brilloY','varY','fraccion_extremos','contraste','contrasteControl'});
end
