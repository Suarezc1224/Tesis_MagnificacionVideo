function comparar_reales(destino,ids)
% Usar una sesión limpia. Continúa filas faltantes del mismo protocolo.
aqui=fileparts(mfilename('fullpath'));
raiz=fileparts(fileparts(fileparts(fileparts(aqui))));
if nargin<1 || isempty(destino), destino=aqui; end
if nargin<2, ids=["M1977","M2009","U05","U11"]; end
if ~isfolder(destino), mkdir(destino); end
prev=path; restaurar=onCleanup(@() path(prev));
csv=fullfile(destino,'mediciones.csv');
previos=strings(0,1);
if isfile(csv)
    t=readtable(csv,'TextType','string'); previos=t.ID;
    assert(all(t.Q==95) && numel(unique(previos))==height(t));
end
base=fullfile(raiz,'Data','Originales');
for id=ids
    path(prev);
    temp=tempname; mkdir(temp); limpiar=onCleanup(@() rmdir(temp,'s'));
    switch id
        case "M1977"
            roi=[113 273 64 64]; f0=3; lo=2.2; hi=3.8;
        case "M2009"
            roi=[145 49 64 64]; f0=4.1; lo=3.3; hi=4.9;
        case "U05"
            roi=[221 388 16 18]; f0=1.6; lo=1.4; hi=1.8;
        case "U11"
            roi=[301 406 16 18]; f0=2; lo=1.8; hi=2.2;
        otherwise, error('Entrada desconocida.');
    end
    color=startsWith(id,"U");
    if color
        origen=fullfile(base,'UBFC-rPPG',"UBFC_"+extractAfter(id,1)+"_15s.avi");
        unidad="G-R"; alfa=4;
    else
        origen=fullfile(base,'CAMELOT',"MVI_"+extractAfter(id,1)+"_10s.avi");
        unidad="px"; alfa=5;
    end
    entrada=fullfile(temp,'roi.avi');
    [im,fs]=recorte(origen,roi,entrada);
    n=size(im,4); ventana=(floor(fs)+1):(n-10);
    [x,~,~,~]=extraer(im,roi);
    qref=fullfile(temp,'control.avi');
    w=VideoWriter(qref,'Motion JPEG AVI'); w.Quality=95; w.FrameRate=fs; open(w); writeVideo(w,im); close(w); clear w
    [tablas,nt]=comprobar_mjpeg(qref); assert(nt==n);
    fprintf('%s, entrada RGB verificada, %d cuadros, %.8f fps. DQT %d bytes.\n',id,n,fs,numel(tablas));
    familias=["Control" "EVM" "PVM"];
    if color, familias=familias(1:2); end
    for familia=familias
        if familia=="Control"
            tipos="MJPEG"; versiones="Control";
        elseif familia=="PVM"
            tipos=["FIR" "Butterworth" "IIR"]; versiones=["Autores" "Tesis"];
        else
            tipos=["Ideal" "Butterworth" "IIR"]; versiones=["Autores" "Tesis"];
            if color, tipos="IdealColor"; end
        end
        for tipo=tipos
            for version=versiones
                modos="Nominal";
                if familia=="Control", modos="Recodificacion"; end
                if tipo=="Ideal", modos(end+1)="Identidad"; end
                if version=="Autores" && (tipo=="Butterworth" || (familia=="PVM" && tipo=="IIR"))
                    modos(end+1)="Equivalente";
                end
                for modo=modos
                    key=strjoin([id familia tipo version modo],"_");
                    if any(previos==key), continue; end
                    path(prev);
                    a=alfa; fl=lo; fh=hi; diseno=fs;
                    if modo=="Identidad" || familia=="Control", a=0; end
                    if modo=="Equivalente"
                        if tipo=="Butterworth"
                            fl=2*lo; fh=2*hi;
                        else
                            z=1-cos(2*pi*[lo hi]/fs); r=sqrt(z.^2+2*z)-z;
                            fl=r(1); fh=r(2); diseno=1;
                        end
                    elseif tipo=="IIR" && familia=="EVM"
                        fl=.4; fh=.05;
                    end
                    fprintf('INICIO %s\n',key);
                    if familia=="Control"
                        avi=qref; seg=NaN;
                    else
                        d=tempname(temp); mkdir(d);
                        configurar_motor(raiz,version,familia);
                        inicio=tic;
                        procesar(entrada,d,version,familia,tipo,a,fl,fh,diseno);
                        seg=toc(inicio);
                        files=dir(fullfile(d,'*.avi')); assert(numel(files)==1);
                        avi=fullfile(d,files.name);
                    end
                    [tq,num]=comprobar_mjpeg(avi); assert(isequal(tq,tablas),'Las tablas JPEG no coinciden.');
                    v=VideoReader(avi); assert(abs(v.FrameRate-fs)<.001 && v.Height==96 && v.Width==96);
                    rgb=read(v); clear v
                    offset=double(version=="Autores" && tipo=="Ideal");
                    assert(size(rgb,4)==num && num==n-10*(version=="Autores" && familia=="EVM")-offset);
                    [y,q,lim,sat]=extraer(rgb,roi); idx=ventana-offset;
                    m=medir_par_real(x(ventana),y(idx),fs,f0,lo,hi,a,color);
                    fila=table(key,id,familia,tipo,version,modo,a,unidad,fs,n,num,offset,95,numel(tq),...
                        lo,hi,f0,fl,fh,diseno,q,lim,mean(sat(idx)),seg,num/seg,...
                        'VariableNames',{'ID','Escena','Familia','Filtro','Version','Modo','Alfa','Unidad','Fs','Nin','Nout',...
                        'Offset','Q','BytesDQT','Desde','Hasta','F0','Arg1','Arg2','FsDiseno','CorrMin','Limites',...
                        'Extremos_pct','Tiempo_s','FPS'});
                    fila=[fila m];
                    assert(isfinite(m.RMSE) && isfinite(m.GananciaBanda));
                    if isfile(csv)
                        writetable(fila,csv,'WriteMode','append','WriteVariableNames',false);
                    else
                        writetable(fila,csv);
                    end
                    fprintf('OK %s G %.4f RMSE %.6f limites %d\n',key,m.GananciaBanda,m.RMSE,lim);
                end
            end
        end
    end
    clear limpiar
end
disp('REALES_Q95_OK')
end

function [im,fs]=recorte(origen,roi,entrada)
v=VideoReader(origen); fs=v.FrameRate;
ini=roi(1:2)-(96-roi(3:4))/2;
im=zeros(96,96,3,v.NumFrames,'uint8'); k=0;
while hasFrame(v)
    k=k+1; rgb=readFrame(v);
    im(:,:,:,k)=rgb(ini(1)+(0:95),ini(2)+(0:95),:);
end
assert(k==size(im,4));
w=VideoWriter(entrada,'Uncompressed AVI'); w.FrameRate=fs; open(w); writeVideo(w,im); close(w);
v=VideoReader(entrada); assert(abs(v.FrameRate-fs)<.001 && isequal(read(v),im));
end

function [x,q,lim,sat]=extraer(im,roi)
ini=(96-roi(3:4))/2;
im=im(ini(1)+(1:roi(3)),ini(2)+(1:roi(4)),:,:);
sat=reshape(100*mean(im==0 | im==255,[1 2 3]),[],1);
if roi(3)==64
    g=double(im); lum=squeeze(.299*g(:,:,1,:)+.587*g(:,:,2,:)+.114*g(:,:,3,:));
    [x,q,lim]=senal_vertical(lum);
else
    x=reshape(mean(double(im(:,:,2,:))-double(im(:,:,1,:)),[1 2]),[],1); q=NaN; lim=0;
end
end

function configurar_motor(raiz,version,familia)
app=fullfile(raiz,'AlgorritmoVM');
if version=="Tesis"
    base=app;
    addpath(fullfile(app,'interfaz_y_evaluacion'),'-begin'); configurar_vm(char(familia));
elseif familia=="EVM"
    base=fullfile(raiz,'Algoritmos','EVM_Matlab');
    pyr=fullfile(base,'matlabPyrTools'); addpath(fullfile(pyr,'MEX'),pyr,base,'-begin');
    assert(endsWith(which('corrDn'),['.' mexext]) && endsWith(which('upConv'),['.' mexext]));
else
    base=fullfile(raiz,'Algoritmos','vidmag-master');
    for s={'matlabPyrTools','Util','pyrToolsExt','Filters','PhaseBased'}
        addpath(fullfile(base,s{1}),'-begin');
    end
    % Ambos escritores son idénticos salvo el valor predeterminado de calidad.
    original=fileread(which('writeVideo')); addpath(fullfile(app,'PVM','Util'),'-begin');
    local=fileread(which('writeVideo'));
    assert(strcmp(strrep(erase(original,char(13)),'quality = 90;','quality = 95;'),erase(local,char(13))));
end
if familia=="EVM"
    nombres={'amplify_spatial_lpyr_temporal_ideal','amplify_spatial_lpyr_temporal_butter',...
        'amplify_spatial_lpyr_temporal_iir','amplify_spatial_Gdown_temporal_ideal','ideal_bandpassing','buildLpyr','corrDn','upConv','reconLpyr'};
else
    nombres={'phaseAmplify','FIRWindowBP','differenceOfIIR','differenceOfButterworths','getFilters','AmplitudeWeightedBlur'};
    assert(startsWith(which('writeVideo'),fullfile(app,'PVM','Util')));
end
for k=1:numel(nombres)
    assert(startsWith(which(nombres{k}),[base filesep],'IgnoreCase',true),'Ruta inesperada para %s',nombres{k});
end
end

function procesar(entrada,d,version,familia,tipo,a,fl,fh,fs)
if familia=="PVM"
    switch tipo
        case "FIR", filtro=@FIRWindowBP;
        case "Butterworth", filtro=@differenceOfButterworths;
        case "IIR", filtro=@differenceOfIIR;
    end
    if version=="Autores", args={false,'octave',2,filtro,1}; else, args={'pyrType','octave','sigma',2,'temporalFilter',filtro}; end
    phaseAmplify(entrada,a,fl,fh,fs,d,args{:});
elseif version=="Autores"
    evm_autores_q95(tipo,entrada,d,a,fl,fh,fs);
else
    switch tipo
        case "Ideal", amplify_spatial_lpyr_temporal_ideal(entrada,d,a,16,fl,fh,fs,0);
        case "Butterworth", amplify_spatial_lpyr_temporal_butter(entrada,d,a,16,fl,fh,fs,0);
        case "IIR", amplify_spatial_lpyr_temporal_iir(entrada,d,a,16,fl,fh,0);
        case "IdealColor", magnificarColorPiramide('EVM',entrada,fullfile(d,'color.avi'),a,fl,fh,fs,[],struct('channels','IQ'));
    end
end
end
