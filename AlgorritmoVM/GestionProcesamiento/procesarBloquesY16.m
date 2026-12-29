function [Z,X,info]=procesarBloquesY16(fuente,metodo,k,nivel,alfa,op)
% PROCESARBLOQUESY16 Procesa intensidad de 16 bits con un par ideal +/-k.
% Z(:,:,j) y X son los coeficientes 2*DFT(k)/N de salida y entrada en DN.
% Salida y Emitir son opcionales y usan alfa(Indice). El consumidor recibe
% (i,cuadroSingle) antes de redondear. Las dos pasadas mantienen el tiempo
% global, incluso si el último bloque es más corto que los demás.
arguments
    fuente (1,1) struct
    metodo (1,1) string {mustBeMember(metodo,["EVM","PVM","Riesz"])}
    k (1,1) double {mustBePositive,mustBeInteger}
    nivel (1,1) double {mustBePositive,mustBeInteger}
    alfa (1,:) double {mustBeNonnegative,mustBeFinite}
    op.Bloque (1,1) double {mustBePositive,mustBeInteger} = 13
    op.Indice (1,1) double {mustBePositive,mustBeInteger} = 1
    op.Salida (1,1) string = ""
    op.Emitir = []
end
inicioReloj=tic;
h=fuente.alto;w=fuente.ancho;n=fuente.n;tipo=char(fuente.tipo);
validateattributes([h w n],{'numeric'},{'integer','positive','numel',3,'finite'});
assert(ismember(string(tipo),["int16","uint16"])&&isa(fuente.abrir,'function_handle'));
assert(k<n/2 && nivel<=1+floor(log2(min(h,w)/10)),'Índice o nivel fuera de rango.');
assert(op.Indice<=numel(alfa) && all(isfinite(single(alfa))),'Alfa o índice inválido.');
assert(isempty(op.Emitir)||isa(op.Emitir,'function_handle'));
escribir=strlength(op.Salida)>0;
emitir=escribir||~isempty(op.Emitir);
if escribir
    carpeta=fileparts(op.Salida);
    if strlength(carpeta)==0,carpeta=string(pwd);end
    assert(isfolder(carpeta)&&~isfile(op.Salida)&&~isfolder(op.Salida),...
        'El destino debe estar libre y su carpeta debe existir.');
end
previo=path;restaurar=onCleanup(@()path(previo));
raiz=fileparts(fileparts(mfilename('fullpath')));
addpath(fullfile(raiz,'interfaz_y_evaluacion'),'-begin');
configurar_vm(char(metodo));
[etapa,finalizar]=vmmCronometro(inicioReloj);
sz=ceil([h w]/2^(nivel-1));evm=metodo=="EVM";
etapa('Descomposicion');
switch metodo
    case "PVM"
        [analizar,sintetizar]=pvmBandasY16(sz);
    case "Riesz"
        [analizar,sintetizar]=rieszBandasY16(sz);
end
etapa('Otros');
B=min(op.Bloque,n);q=numel(alfa);alfa=single(alfa);
t=2*pi*k*(0:n-1)/n;co=cos(t);si=sin(t);
info=struct('pasadas',1,'bloquesPorPasada',ceil(n/B),'ultimoBloque',mod(n-1,B)+1,...
    'cuadrosPorBloque',B,'bytesBloque',h*w*B*2,'emitidos',0,'saturados',0,'tipo',tipo);
% Pasada 1. DFT global de la entrada y de las amplitudes de banda.
xc=zeros(h,w);xs=xc;
etapa('Lectura');
[leer,terminar,cierre]=fuente.abrir();
for inicio=1:B:n
    cantidad=min(B,n-inicio+1);
    etapa('Lectura');
    b=leer(cantidad);
    validar(b,h,w,cantidad,tipo);
    for j=1:cantidad
        etapa('FiltradoTemporal');
        i=inicio+j-1;
        v=double(b(:,:,j));
        xc=xc+co(i)*v;xs=xs+si(i)*v;
        if ~evm
            etapa('Descomposicion');
            a=analizar(ajustar(single(v),sz));
            if i==1, ac=zeros(size(a));as=ac;end
            etapa('FiltradoTemporal');
            ac=ac+co(i)*double(a);as=as+si(i)*double(a);
        end
    end
    clear b
end
etapa('Lectura');
terminar();clear leer terminar cierre
etapa('FiltradoTemporal');
X=complex(xc,-xs)*(2/n);clear xc xs
Z=complex(zeros(h,w,q,'single'));
if evm
    etapa('Descomposicion');
    C=ajustar(single(blurDnClr(real(X),nivel-1)),[h w]);
    S=ajustar(single(blurDnClr(-imag(X),nivel-1)),[h w]);
    etapa('Amplificacion');
    for r=1:q,Z(:,:,r)=single(X)+alfa(r)*complex(C,-S);end
    if ~emitir
        info.rendimiento=registro(info,metodo,k,nivel,alfa,op,finalizar,toc(inicioReloj));
        return
    end
else
    ac=single(ac*(2/n));as=single(as*(2/n));
    co=single(co);si=single(si);
end
% Pasada 2. Aplicar el límite de amplitud antes de proyectar. La síntesis
% es real-lineal, por eso se pueden sintetizar coseno y seno al final.
if escribir
    etapa('Escritura');
    temporal=[tempname(char(carpeta)) '.part'];
    fid=fopen(temporal,'w','ieee-le');assert(fid>=0);
    salida=onCleanup(@()fclose(fid));
end
info.pasadas=2;
etapa('Lectura');
[leer,terminar,cierre]=fuente.abrir();
for inicio=1:B:n
    cantidad=min(B,n-inicio+1);
    etapa('Lectura');
    b=leer(cantidad);validar(b,h,w,cantidad,tipo);
    for j=1:cantidad
        etapa('FiltradoTemporal');
        i=inicio+j-1;v=single(b(:,:,j));
        if evm
            etapa('Amplificacion');
            f=v+alfa(op.Indice)*(C*co(i)+S*si(i));
        else
            etapa('Descomposicion');
            [a,u,nb]=analizar(ajustar(v,sz));
            if i==1
                dc=zeros(numel(a),q,'like',u);ds=dc;
            end
            etapa('FiltradoTemporal');
            bp=ac*co(i)+as*si(i);
            a(nb+1:end)=Inf; % El residuo firmado no se limita.
            for r=1:q
                etapa('Amplificacion');
                d=u.*max(-a,alfa(r)*bp);
                etapa('FiltradoTemporal');
                dc(:,r)=dc(:,r)+d*co(i);
                ds(:,r)=ds(:,r)+d*si(i);
                if emitir&&r==op.Indice
                    etapa('Reconstruccion');
                    f=v+ajustar(sintetizar(d),[h w]);
                end
            end
        end
        if emitir
            etapa('Otros');
            assert(all(isfinite(f),'all'),'Salida no finita en cuadro %d.',i);
            if ~isempty(op.Emitir),op.Emitir(i,f);end
            info.emitidos=info.emitidos+1;
            info.saturados=info.saturados+nnz(f>=double(intmax(tipo))+.5|f<=double(intmin(tipo))-.5);
            if escribir
                etapa('Escritura');
                assert(fwrite(fid,cast(f.',tipo),tipo)==h*w,'Escritura incompleta.');
            end
        end
    end
    clear b
end
etapa('Lectura');
terminar();clear leer terminar cierre
if ~evm
    for r=1:q
        etapa('Reconstruccion');
        C=ajustar(sintetizar(dc(:,r)*(2/n)),[h w]);
        S=ajustar(sintetizar(ds(:,r)*(2/n)),[h w]);
        Z(:,:,r)=single(X)+complex(C,-S);
    end
end
if escribir
    etapa('Escritura');
    clear salida
    assert(dir(temporal).bytes==n*h*w*2 && ~isfile(op.Salida));
    [ok,msg]=movefile(temporal,op.Salida);assert(ok,'%s',msg);
    if info.saturados>0
        warning('GestionY16:Saturacion','Se limitaron %d muestras en la salida de 16 bits.',info.saturados);
    end
end
info.rendimiento=registro(info,metodo,k,nivel,alfa,op,finalizar,toc(inicioReloj));
end

function fila=registro(info,metodo,k,nivel,alfa,op,finalizar,total)
% Una sola fila para todos los valores de alfa de esta llamada.
fila=table(metodo,nivel,k,string(mat2str(alfa)),info.pasadas,info.cuadrosPorBloque, ...
    info.emitidos,strlength(op.Salida)>0,~isempty(op.Emitir),total, ...
    'VariableNames',{'Algoritmo','Nivel','Bin','Alfas','Pasadas','Bloque', ...
    'Emitidos','Escribe_RAW','Usa_consumidor','Tiempo_Procesamiento_s'});
fila=[fila vmmColumnasEtapas(finalizar(total),total)];
end

function validar(b,h,w,n,tipo)
assert(isa(b,tipo)&&isreal(b)&&size(b,1)==h&&size(b,2)==w&&size(b,3)==n&&...
    numel(b)==h*w*n,'Bloque inválido o incompleto.');
end
function v=ajustar(v,sz)
if ~isequal(size(v),sz),v=imresize(v,sz,'bilinear','Antialiasing',true);end
end
