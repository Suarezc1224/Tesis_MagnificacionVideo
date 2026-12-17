function magnificarColorPiramide(metodo,fuente,salida,alpha,baja,alta,fs,progressFcn,options)
% Procesamiento por lotes. Por defecto se amplifica la crominancia I/Q.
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
options.filter=validatestring(options.filter,{'Ideal','BVMF','JerkAware'});
evm=strcmp(metodo,'EVM');
ideal=strcmp(options.filter,'Ideal');
if strcmp(options.channels,'Y')
    channels=1;
else
    channels=2:3;
end
if ideal
    assert(0<baja && baja<alta && alta<fs/2,'Banda ideal fuera del intervalo de captura.');
else
    assert(evm && isequal(channels,1) && options.guidedRadius==0,'BVMF y Jerk-Aware requieren EVM en Y sin guiado adicional.');
    if strcmp(options.filter,'BVMF'), parameter=options.epsilonY; else, parameter=options.beta; end
    validateattributes(options.targetHz,{'numeric'},{'scalar','real','finite','positive','<',fs/2});
    validateattributes(parameter,{'numeric'},{'scalar','real','finite','positive'});
end
v=VideoReader(fuente); hw=[v.Height v.Width]; fps=v.FrameRate;
tam=ceil(hw/4); assert(min(tam)>=10,'Se necesita una imagen mayor para esta pirámide.');
n=0; estimatedFrames=max(1,round(v.Duration*fps));
stackColor=zeros([tam numel(channels) estimatedFrames],'single');
while hasFrame(v)
    n=n+1; frame=readFrame(v);
    assert(size(frame,3)==3,'El modo de color requiere un video RGB.');
    yiq=rgb2ntsc(im2single(frame));
    if evm
        stackColor(:,:,:,n)=blurDnClr(yiq(:,:,channels),2);
    else
        stackColor(:,:,:,n)=imresize(yiq(:,:,channels),tam,'bilinear','Antialiasing',true);
    end
    if ~isempty(progressFcn), progressFcn(0.3*min(n/estimatedFrames,1),'Leyendo canales YIQ'); end
end
if ideal
    f=(0:n-1)*fs/n; f=min(f,fs-f);
    seleccion=f>=baja-1e-10 & f<=alta+1e-10;
    assert(any(seleccion),'La banda elegida no contiene frecuencias de la FFT. La separación es %.4g Hz.',fs/n);
    pasabanda=@(x) real(ifft(fft(x-mean(x,3),[],3).*reshape(single(seleccion),1,1,n),[],3));
end
for ch=1:numel(channels)
    if ~isempty(progressFcn), progressFcn(0.3+0.2*(ch-1),'Filtrando la señal temporal'); end
    stack=reshape(stackColor(:,:,ch,1:n),[tam n]);
    if strcmp(metodo,'PVM')
        cambio=pvmIncrementoColor(stack,alpha,pasabanda);
    elseif strcmp(metodo,'Riesz')
        cambio=rieszIncrementoColor(stack,alpha,pasabanda);
    elseif ideal
        cambio=alpha.*pasabanda(stack);
    else
        cambio=evmIncrementoColor(stack,alpha,fs,options.filter,options.targetHz,parameter);
    end
    stackColor(:,:,ch,1:n)=reshape(cambio,[tam 1 n]);
end
v=VideoReader(fuente); destino=java.io.File(char(salida)); tmp=[tempname(char(destino.getAbsoluteFile().getParent())) '.avi'];
inversa=single(inv(rgb2ntsc(eye(3))));
w=VideoWriter(tmp,'Motion JPEG AVI'); w.Quality=95; w.FrameRate=fps; open(w);
cerrar=onCleanup(@() close(w));
for j=1:n
    im=im2single(readFrame(v)); inc=imresize(stackColor(:,:,:,j),hw,'bilinear');
    if options.guidedRadius>0
        guide=rgb2ntsc(im);
        for ch=1:numel(channels)
            inc(:,:,ch)=vmmGuidedFilter2D(guide(:,:,channels(ch)),inc(:,:,ch), ...
                options.guidedRadius,options.guidedEpsilon);
        end
    end
    delta=reshape(reshape(inc,[],numel(channels))*inversa(channels,:),[hw 3]);
    assert(all(isfinite(delta),'all'));
    writeVideo(w,im2uint8(im+delta));
    if ~isempty(progressFcn), progressFcn(0.7+0.3*j/n,'Reconstruyendo color'); end
end
assert(~hasFrame(v)); clear cerrar; movefile(tmp,salida);
end
