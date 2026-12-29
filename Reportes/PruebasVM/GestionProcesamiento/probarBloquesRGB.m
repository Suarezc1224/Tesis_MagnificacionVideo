function tabla=probarBloquesRGB(destino,antes,escenas,motores)
% Desde la raíz: addpath('Reportes/PruebasVM'); configurar_pruebas_vm;
% Omitir antes para caracterizar el motor anterior a los bloques.
prev=path; restaurar=onCleanup(@() path(prev));
raiz=configurar_pruebas_vm;
base=fullfile(fileparts(raiz),'Data','Originales');
if nargin<2, antes=[]; end
if nargin<3, escenas=["Sintetico","M1977","U05"]; end
if ~isempty(antes), previo=readtable(antes,'TextType','string'); end
assert(~isfile(destino),'Use un CSV nuevo.');
tabla=table;
for caso=escenas
    d=tempname; mkdir(d); limpiar=onCleanup(@() rmdir(d,'s'));
    entrada=fullfile(d,'clip.avi'); [n,lo,hi]=preparar(caso,base,entrada);
    v=VideoReader(entrada); fs=v.FrameRate; h=v.Height; w=v.Width; clear v
    casos=["EVM_Ideal","EVM_Butter","EVM_IIR","PVM_FIR","PVM_Butter","PVM_IIR","Riesz_Butter", ...
        "EVM_IQ","PVM_IQ","Riesz_IQ","EVM_Y","PVM_Y","Riesz_Y","EVM_Ideal_GF","PVM_FIR_GF", ...
        "Riesz_Butter_GF","PVM_FIR_GDGIF","EVM_IQ_GF","PVM_IQ_GF","Riesz_IQ_GF"];
    if caso=="M1977", casos=casos(1:7); elseif caso=="U05", casos=casos(8:10); end
    if nargin>3, casos=casos(ismember(casos,motores)); end
    for id=casos
        familia=char(extractBefore(id,"_")); configurar_vm(familia);
        args={entrada,id,fs,lo,hi};
        if isempty(antes)
            ref=motor(d,args{:},[]);
        else
            ref=motor(d,args{:},Inf);
        end
        a=VideoReader(ref);
        if ~isempty(antes)
            mb=0.015625; % 16 KiB por bloque de series sin contar temporales.
            if caso~="Sintetico", mb=0.0625; end
            [archivo,ejecucion]=motor(d,args{:},mb);
            b=VideoReader(archivo);
            assert(a.FrameRate==b.FrameRate && a.Width==b.Width && a.Height==b.Height);
        end
        md=java.security.MessageDigest.getInstance('SHA-256');
        j=0; dif=0; mx=0;
        while hasFrame(a)
            j=j+1; x=readFrame(a);
            if ~isempty(antes)
                y=readFrame(b); err=abs(int16(x)-int16(y));
                dif=dif+nnz(err); mx=max(mx,double(max(err(:))));
            else
                y=x;
            end
            md.update(typecast(y(:),'int8'));
        end
        assert(j==n && a.Height==h && a.Width==w && abs(a.FrameRate-fs)<1e-4);
        hash=string(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
        fila=table(caso,id,j,h,w,fs,hash,'VariableNames',{'Escena','Motor','Cuadros','Alto','Ancho','FPS','SHA256'});
        if ~isempty(antes)
            assert(~hasFrame(b)); clear b
            ant=previo(previo.Escena==caso & previo.Motor==id,:);
            assert(height(ant)==1 && ant.Cuadros==j && ant.Alto==h && ant.Ancho==w && abs(ant.FPS-fs)<1e-4);
            fila.IgualPrevio=ant.SHA256==hash;
            fila.Diferencias=dif; fila.Maximo=mx;
            fila.Ejecucion=string(ejecucion);
            fprintf('%s %s previo=%d diferencias=%d maximo=%d\n',caso,id,fila.IgualPrevio,dif,mx);
        end
        clear a
        tabla=[tabla;fila]; %#ok<AGROW>
        writetable(tabla,destino);
    end
    clear limpiar
end
if ~isempty(antes), assert(all(tabla.IgualPrevio & tabla.Diferencias==0),'Diferencias detectadas.'); end
disp('RGB_OK')
end

function [salida,ejecucion]=motor(d,entrada,id,fs,lo,hi,mb)
bytes=[];
carpeta=tempname(d); mkdir(carpeta);
salida=fullfile(carpeta,'resultado.avi');
gf=2*endsWith(id,"_GF"); gd=2*endsWith(id,"_GDGIF");
r={gf,.01,@(~) []}; p={};
op=struct('channels','IQ','guidedRadius',gf);
if ~isempty(mb)
    r{4}=struct('MemoriaMB',mb); p={'MemoriaMB',mb}; op.MemoriaMB=mb;
end
if contains(id,"_IQ") || endsWith(id,"_Y")
    if endsWith(id,"_Y"), op.channels='Y'; end
    bytes=magnificarColorPiramide(char(extractBefore(id,"_")),entrada,salida,4,lo,hi,fs,[],op);
elseif startsWith(id,"EVM_Ideal")
    [salida,bytes]=amplify_spatial_lpyr_temporal_ideal(entrada,carpeta,5,16,lo,hi,fs,.1,[],r{:});
elseif id=="EVM_Butter"
    salida=amplify_spatial_lpyr_temporal_butter(entrada,carpeta,5,16,lo,hi,fs,.1,[]);
elseif id=="EVM_IIR"
    salida=amplify_spatial_lpyr_temporal_iir(entrada,carpeta,5,16,.4,.05,.1,[]);
elseif startsWith(id,"PVM")
    f=@FIRWindowBP;
    if id=="PVM_Butter", f=@differenceOfButterworths; elseif id=="PVM_IIR", f=@differenceOfIIR; end
    [arch,bytes]=phaseAmplify(entrada,5,lo,hi,fs,carpeta,'sigma',2,'temporalFilter',f, ...
         'guidedRadius',gf,'gdgifRadius',gd,p{:});
    salida=fullfile(carpeta,arch);
else
    rieszMagnifyVideo(entrada,salida,5,lo,hi,'Verbose',false,'GuidedRadius',gf);
end
if isempty(bytes)
    ejecucion='Cuadro a cuadro';
else
    if ~isempty(mb), assert(bytes==mb*2^20); end
    ejecucion=vmModoRGB(bytes);
end
end

function [n,lo,hi]=preparar(caso,base,entrada)
w=VideoWriter(entrada,'Uncompressed AVI');
if caso=="Sintetico"
    n=49; fs=24; lo=1.5; hi=2.5;
    [x,y]=meshgrid(1:96,1:80);
elseif caso=="M1977"
    n=100; lo=2.2; hi=3.8;
    v=VideoReader(fullfile(base,'CAMELOT','MVI_1977_10s.avi'));
    fs=v.FrameRate; fila=97; col=257;
else
    n=90; lo=1.4; hi=1.8;
    v=VideoReader(fullfile(base,'UBFC-rPPG','UBFC_05_15s.avi'));
    fs=v.FrameRate; fila=181; col=349;
end
w.FrameRate=fs; open(w); cerrar=onCleanup(@() close(w));
for j=1:n
    if caso=="Sintetico"
        t=(j-1)/fs; s=sin(4*pi*t)+.35*cos(14*pi*t);
        a=120+52*cos(2*pi*(x-.37*s)/11)+13*sin((y+s)/3)+6*cos(x.*y/48);
        im=uint8(cat(3,a+7*s,a-4*s,a+2*s));
    else
        x=readFrame(v); im=x(fila:fila+95,col:col+95,:);
    end
    writeVideo(w,im);
end
end
