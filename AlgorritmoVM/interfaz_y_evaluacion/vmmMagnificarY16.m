function [Z,X] = vmmMagnificarY16(metodo,x,k,nivel,alfa,emitir,indice)
% VMMMAGNIFICARY16 Modo Y monocromo nativo, filtro ideal en +/-k (base 0).
% Entradas [alto,ancho,N] int16 o uint16. Z(:,:,j) es el coeficiente
% complejo 2*DFT(k)/N del resultado ANTES de redondear la salida. X es el
% de la entrada. emitir(i,cuadro) recibe opcionalmente el resultado completo
% en DN single para alfa(indice), incluidos los armónicos de la no linealidad.
if nargin<6, emitir=[]; end
if nargin<7, indice=1; end
metodo=validatestring(metodo,{'EVM','PVM','Riesz'});
validateattributes(x,{'int16','uint16'},{'real','nonempty','3d'});
[h,w,n]=size(x);
validateattributes(k,{'numeric'},{'integer','positive','scalar','<',n/2});
validateattributes(nivel,{'numeric'},{'integer','positive','scalar','<=',floor(log2(min(h,w)/10))+1});
validateattributes(alfa,{'numeric'},{'vector','nonnegative','real','finite','nonempty'});
validateattributes(indice,{'numeric'},{'integer','positive','scalar','<=',numel(alfa)});
assert(isempty(emitir)||isa(emitir,'function_handle'));
configurar_vm(metodo);
alfa=single(alfa(:)'); q=numel(alfa); sz=ceil([h w]/2^(nivel-1));
t=2*pi*k*(0:n-1)/n; co=cos(t); si=sin(t);
% Suma en doble precisión para las unidades originales y la referencia.
xc=zeros(h,w); xs=xc;
for i=1:n
    v=double(x(:,:,i));xc=xc+co(i)*v;xs=xs+si(i)*v;
end
X=complex(xc,-xs)*(2/n);clear xc xs
Z=complex(zeros(h,w,q,'single'));
if strcmp(metodo,'EVM')
    % En esta rama todas las operaciones del incremento son lineales.
    C=blurDnClr(real(X),nivel-1);S=blurDnClr(-imag(X),nivel-1);
    C=ampliar(single(C),[h w]);S=ampliar(single(S),[h w]);
    for j=1:q, Z(:,:,j)=single(X)+alfa(j)*complex(C,-S); end
    if ~isempty(emitir)
        for i=1:n
            emitir(i,single(x(:,:,i))+alfa(indice)*(C*co(i)+S*si(i)));
        end
    end
    return
end
if strcmp(metodo,'PVM')
    [analizar,sintetizar]=pvmBandasY16(sz);
else
    [analizar,sintetizar]=rieszBandasY16(sz);
end
% Una pasada para la proyección de la amplitud de cada banda. El último
% bloque es el residuo firmado. La separación en dos pasadas evita guardar
% todas las pirámides en RAM.
for i=1:n
    v=reducir(x(:,:,i),sz);
    a=analizar(v);
    if i==1
        ac=zeros(size(a));as=ac;
    end
    ac=ac+co(i)*double(a);as=as+si(i)*double(a);
end
ac=single(ac*(2/n));as=single(as*(2/n));co=single(co);si=single(si);
% La síntesis es real-lineal. Proyectar los incrementos DESPUÉS del
% recorte y antes de la síntesis preserva exactamente el bin de interés.
for i=1:n
    [a,u,nb]=analizar(reducir(x(:,:,i),sz));
    if i==1
        dc=zeros(numel(a),q,'like',u); ds=dc;
    end
    bp=ac*co(i)+as*si(i);
    a(nb+1:end)=Inf;
    for j=1:q
        d=u.*max(-a,alfa(j)*bp);
        dc(:,j)=dc(:,j)+d*co(i);
        ds(:,j)=ds(:,j)+d*si(i);
        if j==indice && ~isempty(emitir)
            emitir(i,single(x(:,:,i))+ampliar(sintetizar(d),[h w]));
        end
    end
end
for j=1:q
    C=ampliar(sintetizar(dc(:,j)*(2/n)),[h w]);
    S=ampliar(sintetizar(ds(:,j)*(2/n)),[h w]);
    Z(:,:,j)=single(X)+complex(C,-S);
end
end

function a=reducir(a,sz)
a=single(a);
if ~isequal(size(a),sz),a=imresize(a,sz,'bilinear','Antialiasing',true);end
end
function a=ampliar(a,sz)
if ~isequal(size(a),sz),a=imresize(a,sz,'bilinear');end
end
