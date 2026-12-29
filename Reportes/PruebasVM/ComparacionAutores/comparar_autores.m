function resultados=comparar_autores(destino,soloControl)
% Ejecutar desde ComparacionAutores en una sesión limpia. Ver PROTOCOLO.md.
aqui=fileparts(mfilename('fullpath'));
raiz=fileparts(fileparts(fileparts(aqui)));
if nargin<1 || isempty(destino), destino=aqui; end
if nargin<2, soloControl=false; end
if ~isfolder(destino), mkdir(destino); end
csv=fullfile(destino,'videos.csv');
if soloControl, csv=fullfile(destino,'controles.csv'); end
assert(~isfile(csv),'Elija otra carpeta para conservar el registro.');
original=path;
restaurar=onCleanup(@() path(original));
tmp=tempname; mkdir(tmp);
limpiar=onCleanup(@() rmdir(tmp,'s'));
fs=24; n=120; t=(0:n-1)'/fs; lo=1.8; hi=3;
s=sin(2*pi*2.4*t); lenta=sin(2*pi*1.2*t+.45); rapida=sin(2*pi*7.2*t-.7);
escenas=["Pura" "Mixta" "Color"];
indices=1:3;
if soloControl, indices=2; end
for j=indices
    f=fullfile(tmp,escenas(j)+".avi");
    w=VideoWriter(char(f),'Uncompressed AVI'); w.FrameRate=fs; open(w);
    for k=1:n
        if j==3
            c=8*s(k)+5*lenta(k)+3*rapida(k);
            im=repmat(reshape(128+[.663 -.337 0]*c,1,1,3),96,96);
        else
            x=.16*s(k)+(j==2)*(.10*lenta(k)+.06*rapida(k));
            im=repmat(128+60*cos(2*pi*((0:95)-x)/16),96,1,3);
        end
        writeVideo(w,uint8(im));
    end
    close(w);
    entrada(j)=f;
    senal{j}=medir(char(f),j==3,fs);
end
clear w
resultados=table;
if soloControl
    resultados=control_codec(raiz,tmp,char(entrada(2)),senal{2},t,fs,lo,hi,original);
    writetable(resultados,csv);
    disp('CONTROLES_OK');
    return
end
for familia=["EVM" "PVM"]
    for version=["Autores" "Tesis"]
        path(original);
        motor=activar(raiz,familia,version);
        fprintf('\n%s %s %s\n',familia,version,motor);
        if familia=="EVM", tipos=["Ideal" "Butterworth" "IIR"]; else, tipos=["FIR" "Butterworth" "IIR"]; end
        for j=1:3
            if j==3 && familia=="PVM", continue; end
            lista=tipos;
            if j==3, lista="IdealColor"; end
            for tipo=lista
                controles="Nominal";
                if j==2 && familia=="EVM" && tipo=="Ideal", controles(end+1)="AlfaCero"; end
                if j==2 && version=="Autores" && (tipo=="Butterworth" || (familia=="PVM" && tipo=="IIR"))
                    controles(end+1)="CortesEquivalentes";
                end
                for control=controles
                    a=4; lambda=16; fl=lo; fh=hi; freq=fs;
                    if control=="AlfaCero", a=0; lambda=32; end
                    if control=="CortesEquivalentes"
                        if tipo=="Butterworth"
                            fl=2*lo; fh=2*hi;
                        else
                            z=1-cos(2*pi*[lo hi]/fs); r=sqrt(z.^2+2*z)-z;
                            fl=r(1); fh=r(2); freq=1;
                        end
                    end
                    dirout=tempname(tmp); mkdir(dirout);
                    fprintf('CASO %s %s %s %s %s\n',familia,version,escenas(j),tipo,control);
                    [seg,funcion]=ejecutar(char(entrada(j)),dirout,version,familia,tipo,a,lambda,fl,fh,freq);
                    files=dir(fullfile(dirout,'*.avi')); assert(numel(files)==1);
                    [y,sat]=medir(fullfile(dirout,files.name),j==3,fs);
                    desfase=double(version=="Autores" && tipo=="Ideal");
                    ventana=41:100; v=ventana-desfase;
                    assert(numel(y)==n-10*double(version=="Autores" && familia=="EVM")-desfase);
                    m=metricas(senal{j}(ventana),y(v),t(ventana),a);
                    if familia=="EVM" && tipo=="IIR", fl=.4; fh=.05; end
                    unidad="px"; if j==3, unidad="R-G"; end
                    fila=table(familia,version,escenas(j),tipo,control,a,unidad,fl,fh,freq,numel(y),desfase, ...
                        mean(sat(v)),seg,numel(y)/seg,string(strrep(funcion,[raiz filesep],'')), ...
                        'VariableNames',{'Familia','Version','Escena','Filtro','Control','Alfa','Unidad', ...
                        'Arg1','Arg2','FsDiseno','Cuadros','Offset','Extremos_pct','Tiempo_s','FPS_salida','Funcion'});
                    fila=[fila m];
                    if isempty(resultados)
                        resultados=fila; writetable(fila,csv);
                    else
                        resultados=[resultados;fila]; %#ok<AGROW>
                        writetable(fila,csv,'WriteMode','append','WriteVariableNames',false);
                    end
                    fprintf('OK %d cuadros, RMSE %.6f, ganancia %.3f\n',numel(y),m.RMSE,m.Ganancia);
                end
            end
        end
    end
end
assert(height(resultados)==31);
disp('COMPARACION_AUTORES_OK')
end

function motor=activar(raiz,familia,version)
if version=="Autores"
    if familia=="EVM"
        base=fullfile(raiz,'Algoritmos','EVM_Matlab');
        pyr=fullfile(base,'matlabPyrTools');
        addpath(fullfile(pyr,'MEX'),pyr,base,'-begin');
        assert(endsWith(which('corrDn'),['.' mexext]) && endsWith(which('upConv'),['.' mexext]));
    else
        base=fullfile(raiz,'Algoritmos','vidmag-master');
        for s={'matlabPyrTools','Util','pyrToolsExt','Filters','PhaseBased'}
            addpath(fullfile(base,s{1}),'-begin');
        end
    end
else
    base=fullfile(raiz,'AlgorritmoVM');
    addpath(fullfile(base,'interfaz_y_evaluacion'),'-begin');
    configurar_vm(char(familia));
end
if familia=="EVM"
    nombres={'amplify_spatial_lpyr_temporal_ideal','amplify_spatial_lpyr_temporal_butter',...
        'amplify_spatial_lpyr_temporal_iir','ideal_bandpassing','buildLpyr','corrDn','upConv','reconLpyr'};
else
    nombres={'phaseAmplify','FIRWindowBP','differenceOfIIR','differenceOfButterworths','getFilters','AmplitudeWeightedBlur','writeVideo'};
end
for k=1:numel(nombres)
    assert(startsWith(which(nombres{k}),[base filesep],'IgnoreCase',true),'Ruta inesperada para %s: %s',nombres{k},which(nombres{k}));
end
motor=which(nombres{1});
end

function [seg,funcion]=ejecutar(entrada,d,version,familia,tipo,a,lambda,fl,fh,fs)
if familia=="PVM"
    switch tipo
        case "FIR", filtro=@FIRWindowBP;
        case "Butterworth", filtro=@differenceOfButterworths;
        case "IIR", filtro=@differenceOfIIR;
    end
    fn=@phaseAmplify;
    if version=="Autores", args={false,'octave',2,filtro,1}; else, args={'pyrType','octave','sigma',2,'temporalFilter',filtro}; end
    args=[{entrada,a,fl,fh,fs,d} args];
else
    args={entrada,d,a,lambda,fl,fh,fs,0};
    switch tipo
        case "Ideal", fn=@amplify_spatial_lpyr_temporal_ideal;
        case "Butterworth", fn=@amplify_spatial_lpyr_temporal_butter;
        case "IIR", fn=@amplify_spatial_lpyr_temporal_iir; args={entrada,d,a,lambda,.4,.05,0};
        case "IdealColor"
            if version=="Autores"
                fn=@amplify_spatial_Gdown_temporal_ideal; args={entrada,d,a,2,fl,fh,fs,1};
            else
                fn=@magnificarColorPiramide; args={'EVM',entrada,fullfile(d,'color.avi'),a,fl,fh,fs,[],struct('channels','IQ')};
            end
    end
end
funcion=which(func2str(fn));
inicio=tic; fn(args{:}); seg=toc(inicio);
end

function tabla=control_codec(raiz,tmp,entrada,x,t,fs,lo,hi,original)
path(original);
activar(raiz,"PVM","Autores");
tes=fullfile(raiz,'AlgorritmoVM','PVM','Filters');
addpath(tes,'-begin');
assert(startsWith(which('phaseAmplify'),fullfile(raiz,'Algoritmos')));
assert(startsWith(which('writeVideo'),fullfile(raiz,'Algoritmos')));
% AmplitudeWeightedBlur.m es idéntico en ambas carpetas.
for nombre={'FIRWindowBP','differenceOfButterworths','differenceOfIIR'}
    assert(startsWith(which(nombre{1}),tes));
end
ventana=41:100; tabla=table;
for filtro=["FIR" "Butterworth" "IIR" "MJPEG_base" "MJPEG_90" "MJPEG_95"]
    d=tempname(tmp); mkdir(d);
    if startsWith(filtro,'MJPEG')
        a=0; archivo=fullfile(d,'control.avi');
        v=VideoReader(entrada); w=VideoWriter(archivo); w.FrameRate=fs;
        if filtro=="MJPEG_90", w.Quality=90; elseif filtro=="MJPEG_95", w.Quality=95; end
        calidad=w.Quality; open(w);
        while hasFrame(v), writeVideo(w,readFrame(v)); end
        close(w); clear v w
    else
        a=4; calidad=90;
        ejecutar(entrada,d,"Autores","PVM",filtro,a,16,lo,hi,fs);
        salida=dir(fullfile(d,'*.avi')); assert(numel(salida)==1);
        archivo=fullfile(d,salida.name);
    end
    y=medir(archivo,false,fs); assert(numel(y)==120);
    m=metricas(x(ventana),y(ventana),t(ventana),a);
    fila=[table(filtro,calidad,a,'VariableNames',{'Control','Calidad','Alfa'}) m];
    if isempty(tabla), tabla=fila; else, tabla=[tabla;fila]; end %#ok<AGROW>
end
disp(tabla(:,{'Control','Calidad','RMSE'}))
end

function [x,sat]=medir(archivo,color,fs)
v=VideoReader(archivo); assert(v.FrameRate==fs && v.Width==96 && v.Height==96);
rgb=double(read(v)); sat=reshape(100*mean(rgb==0 | rgb==255,[1 2 3]),[],1);
rgb=rgb(17:80,17:80,:,:);
if color
    x=reshape(mean(rgb(:,:,1,:)-rgb(:,:,2,:),[1 2]),[],1);
else
    y=mean(.299*rgb(:,:,1,:)+.587*rgb(:,:,2,:)+.114*rgb(:,:,3,:),1);
    c=reshape(mean(y.*exp(-2i*pi*(16:79)/16),2),[],1);
    x=-16*angle(c)/(2*pi);
end
end

function m=metricas(x,y,t,a)
x=x(:)-mean(x); y=y(:)-mean(y); t=t(:);
ang=2*pi*t*[2.4 1.2 7.2];
X=[sin(ang) cos(ang) ones(size(t))];
bx=X\x; by=X\y;
cx=bx(1:3)+1i*bx(4:6); cy=by(1:3)+1i*by(4:6);
objetivo=x+a*X(:,[1 4])*bx([1 4]);
normal=NaN;
if a>0
    escala=a*abs(cx(1))/abs(cy(1)-cx(1));
    normal=sqrt(mean((x+escala*(y-x)-objetivo).^2));
end
m=table(abs(cx(1)),abs(cy(1)),abs(cy(1)/cx(1)),angle(cy(1)/cx(1))*180/pi, ...
    abs(cy(2)-cx(2)),abs(cy(3)-cx(3)),sqrt(mean((y-objetivo).^2)),normal, ...
    'VariableNames',{'AmplitudIn','AmplitudOut','Ganancia','Fase_deg','Cambio_1p2','Cambio_7p2','RMSE','RMSE_norm'});
end
