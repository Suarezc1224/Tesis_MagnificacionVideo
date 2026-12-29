function bytes=magnificarColorPiramide(metodo,fuente,salida,alpha,baja,alta,fs,progressFcn,options,etapa)
% Procesamiento por lotes. Por defecto se amplifica la crominancia I/Q.
if nargin<10, etapa=@(~) []; end
if nargin<8, progressFcn=[]; end
if nargin<9, options=struct; end
metodo=validatestring(metodo,{'EVM','PVM','Riesz'}); configurar_vm(metodo);
if ~isfield(options,'channels'), options.channels='IQ'; end
if ~isfield(options,'filter'), options.filter='Ideal'; end
if ~isfield(options,'guidedRadius'), options.guidedRadius=0; end
if ~isfield(options,'guidedEpsilon'), options.guidedEpsilon=0.01; end
validateattributes(options.guidedRadius,{'numeric'},{'real','scalar','integer','nonnegative','finite'});
validateattributes(options.guidedEpsilon,{'numeric'},{'real','scalar','finite','positive'});
validateattributes(alpha,{'numeric'},{'scalar','real','finite','nonnegative'});
validateattributes(fs,{'numeric'},{'scalar','real','finite','positive'});
options.channels=validatestring(options.channels,{'IQ','Y'});
assert(~isfield(options,'profile') || ~strcmpi(options.profile,'Comun'), ...
    'VM:PerfilTemporal','El perfil común se retiró. Use el filtro de referencia del método.');
options.filter=validatestring(options.filter,{'Ideal','BVMF','JerkAware'});
evm=strcmp(metodo,'EVM');
especial=ismember(options.filter,{'BVMF','JerkAware'});
if strcmp(options.channels,'Y')
    channels=1;
else
    channels=2:3;
end
if ~especial
    assert(0<baja && baja<alta && alta<fs/2,'Banda ideal fuera del intervalo de captura.');
else
    assert(evm && isequal(channels,1) && options.guidedRadius==0,'BVMF y Jerk-Aware requieren EVM en Y sin guiado adicional.');
    if strcmp(options.filter,'BVMF'), parameter=options.epsilonY; else, parameter=options.beta; end
    validateattributes(options.targetHz,{'numeric'},{'scalar','real','finite','positive','<',fs/2});
    validateattributes(parameter,{'numeric'},{'scalar','real','finite','positive'});
end
etapa('Lectura');
v=VideoReader(fuente); hw=[v.Height v.Width]; fps=v.FrameRate;
tam=ceil(hw/4); assert(min(tam)>=10,'Se necesita una imagen mayor para esta pirámide.');
n=0; estimatedFrames=max(1,round(v.Duration*fps));
% Prefijo opcional para una entrada periódica ya comprobada por el llamador.
limite=Inf;
if isfield(options,'PeriodoVerificado')
    limite=options.PeriodoVerificado;
    validateattributes(limite,{'numeric'},{'scalar','integer','finite','positive'});
    assert(mod(estimatedFrames,limite)==0,'El periodo no divide el total de cuadros.');
    estimatedFrames=limite;
end
if ~isfield(options,'MemoriaMB'), options.MemoriaMB=0; end
pixeles=prod(tam)*estimatedFrames;
bytes=vmPlanRGB(options.MemoriaMB,64*pixeles,32*pixeles);
disco=isfinite(bytes);
if disco
    pilas=cell(1,numel(channels));
    for ch=1:numel(channels)
        pilas{ch}=vmPilaRGB(tam,'single',false,bytes);
    end
else
    stackColor=zeros([tam numel(channels) estimatedFrames],'single');
end
while n<limite && hasFrame(v)
    etapa('Lectura');
    n=n+1; frame=readFrame(v);
    assert(size(frame,3)==3,'El modo de color requiere un video RGB.');
    yiq=rgb2ntsc(im2single(frame));
    etapa('Descomposicion');
    if evm
        plano=blurDnClr(yiq(:,:,channels),2);
    else
        plano=imresize(yiq(:,:,channels),tam,'bilinear','Antialiasing',true);
    end
    if disco
        for ch=1:numel(channels), pilas{ch}.guardar(n,plano(:,:,ch)); end
    else
        stackColor(:,:,:,n)=plano;
    end
    etapa('Otros');
    if ~isempty(progressFcn), progressFcn(0.3*min(n/estimatedFrames,1),'Leyendo canales YIQ'); end
end
if ~especial
    etapa('FiltradoTemporal');
    f=(0:n-1)*fs/n; f=min(f,fs-f);
    seleccion=f>=baja-1e-10 & f<=alta+1e-10;
    assert(any(seleccion),'La banda elegida no contiene frecuencias de la FFT. La separación es %.4g Hz.',fs/n);
    pasabanda=@(x) real(ifft(fft(x-mean(x,3),[],3).*reshape(single(seleccion),1,1,n),[],3));
end
for ch=1:numel(channels)
    etapa('Otros');
    if ~isempty(progressFcn), progressFcn(0.3+0.2*(ch-1),'Filtrando la señal temporal'); end
    if disco
        if especial
            evmColorBloques(pilas{ch},alpha,fs,options.filter,options.targetHz,parameter,etapa);
        elseif strcmp(metodo,'PVM')
            pvmColorBloques(pilas{ch},alpha,pasabanda,etapa);
        elseif strcmp(metodo,'Riesz')
            rieszColorBloques(pilas{ch},alpha,pasabanda,etapa);
        else
            etapa('FiltradoTemporal');
            pilas{ch}.filtrar(@(x) amplificar(x,pasabanda,alpha,etapa));
        end
        continue
    end
    stack=reshape(stackColor(:,:,ch,1:n),[tam n]);
    if strcmp(metodo,'PVM')
        cambio=pvmIncrementoColor(stack,alpha,pasabanda,etapa);
    elseif strcmp(metodo,'Riesz')
        cambio=rieszIncrementoColor(stack,alpha,pasabanda,etapa);
    elseif ~especial
        etapa('FiltradoTemporal');
        cambio=pasabanda(stack);
        etapa('Amplificacion');
        cambio=alpha.*cambio;
    else
        cambio=evmIncrementoColor(stack,alpha,fs,options.filter,options.targetHz,parameter,etapa);
    end
    stackColor(:,:,ch,1:n)=reshape(cambio,[tam 1 n]);
end
etapa('Lectura');
v=VideoReader(fuente); destino=java.io.File(char(salida)); tmp=[tempname(char(destino.getAbsoluteFile().getParent())) '.avi'];
inversa=single(inv(rgb2ntsc(eye(3))));
etapa('Escritura');
w=VideoWriter(tmp,'Motion JPEG AVI'); w.Quality=95; w.FrameRate=fps; open(w);
cerrar=onCleanup(@() close(w));
for j=1:n
    etapa('Lectura');
    im=im2single(readFrame(v));
    etapa('Reconstruccion');
    if disco
        reducido=zeros([tam numel(channels)],'single');
        for ch=1:numel(channels), reducido(:,:,ch)=pilas{ch}.leer(j); end
    else
        reducido=stackColor(:,:,:,j);
    end
    inc=imresize(reducido,hw,'bilinear');
    if options.guidedRadius>0
        etapa('Complemento');
        guide=rgb2ntsc(im);
        for ch=1:numel(channels)
            inc(:,:,ch)=vmmGuidedFilter2D(guide(:,:,channels(ch)),inc(:,:,ch), ...
                options.guidedRadius,options.guidedEpsilon);
        end
    end
    etapa('Reconstruccion');
    delta=reshape(reshape(inc,[],numel(channels))*inversa(channels,:),[hw 3]);
    assert(all(isfinite(delta),'all'));
    etapa('Escritura');
    rgb=im2uint8(im+delta);
    if isfield(options,'observarRGB'), options.observarRGB(rgb); end
    writeVideo(w,rgb);
    etapa('Otros');
    if ~isempty(progressFcn), progressFcn(0.7+0.3*j/n,'Reconstruyendo color'); end
end
etapa('Escritura');
assert((isfinite(limite) && n==limite) || (isinf(limite) && ~hasFrame(v)));
clear cerrar; movefile(tmp,salida);
end

function y=amplificar(x,pasabanda,alpha,etapa)
etapa('FiltradoTemporal');
y=pasabanda(x);
etapa('Amplificacion');
y=alpha.*y;
end
