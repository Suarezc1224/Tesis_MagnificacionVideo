function inspeccionar_etapas()
%INSPECCIONAR_ETAPAS Una banda REAL representativa de PVM; no procesa todo PVM.
base=fileparts(mfilename('fullpath')); raiz=fileparts(base);
datos=fullfile(base,'datos');
if ~isfolder(datos), mkdir(datos); end
anterior=path; restaurar=onCleanup(@() path(anterior)); %#ok<NASGU>
addpath(fullfile(raiz,'Tesis2','vidmag-master','Filters'));
addpath(fullfile(raiz,'Tesis2','vidmag-master','pyrToolsExt'));
nombres={'video_barra_horizontal.avi','video_rectangulo_vertical.avi','video_circulo_brillo.avi'};
puntos=[180 200;200 180;230 200]; alpha=15; fs=30; sigma=3;
filtrosTemporales={@FIRWindowBP,@differenceOfButterworths,@differenceOfIIR};
etiquetas={'FIR circular','Butterworth','IIR'};
for caso=1:3
    fuente=fullfile(raiz,'Data',nombres{caso}); lector=VideoReader(fuente);
    vid=read(lector); [alto,ancho,~,N]=size(vid);
    assert(alto==400 && ancho==400 && N==300 && lector.FrameRate==30);
    ht=maxSCFpyrHt(zeros(alto,ancho));
    filtros=getFilters([alto ancho],2.^[0:-1:-ht],4);
    [recortes,indices]=getFilterIDX(filtros);
    yiq=rgb2ntsc(im2single(vid(:,:,:,1))); F=single(fftshift(fft2(yiq(:,:,1))));
    candidatos=2:9; amplitudes=zeros(size(candidatos)); puntosBanda=zeros(numel(candidatos),2);
    for k=1:numel(candidatos)
        j=candidatos(k); c=construir(F,j,recortes,indices); [h,w]=size(c);
        u=min(w,max(1,round((puntos(caso,1)-1)*w/ancho+1)));
        v=min(h,max(1,round((puntos(caso,2)-1)*h/alto+1)));
        puntosBanda(k,:)=[u v]; amplitudes(k)=abs(c(v,u));
    end
    [~,ganador]=max(amplitudes); j=candidatos(ganador);
    punto=puntosBanda(ganador,:); u=punto(1); v=punto(2);
    referencia=construir(F,j,recortes,indices); faseReferencia=angle(referencia);
    [h,w]=size(referencia); delta=zeros(h,w,N,'single'); amplitud=delta;
    series=struct('n',(0:N-1)','tiempo',(0:N-1)'/fs,'amplitud',zeros(N,1), ...
        'fase_absoluta',zeros(N,1),'fase_envuelta',zeros(N,1), ...
        'filtrada',zeros(N,3),'suavizada',zeros(N,3),'fase_anadida',zeros(N,3));
    ejemplo=round((32/15)*fs)+1; mapas=struct();
    for n=1:N
        yiq=rgb2ntsc(im2single(vid(:,:,:,n)));
        F=single(fftshift(fft2(yiq(:,:,1)))); c=construir(F,j,recortes,indices);
        delta(:,:,n)=single(mod(pi+angle(c)-faseReferencia,2*pi)-pi);
        amplitud(:,:,n)=abs(c); series.amplitud(n)=abs(c(v,u));
        series.fase_absoluta(n)=angle(c(v,u)); series.fase_envuelta(n)=delta(v,u,n);
        if n==ejemplo
            mapas.entrada=yiq(:,:,1); mapas.amplitud=abs(c); mapas.delta=delta(:,:,n);
            coefEjemplo=c;
        end
    end
    clear vid F c;
    % Control sin cuantizar para brillo: mismo modelo analitico de la fuente,
    % convertido a single, y exactamente el mismo analisis espacial.
    if caso==3
        [X,Y]=meshgrid(1:ancho,1:alto);
        P=.5*(1+tanh((30-hypot(X-200,Y-200))/.8));
        series.fase_sin_cuantizar=zeros(N,1);
        for n=1:N
            ideal=single(.2+(.6+.02*sin(4*pi*series.tiempo(n)))*P);
            ci=construir(single(fftshift(fft2(ideal))),j,recortes,indices);
            if n==1, phi0=angle(ci(v,u)); end
            series.fase_sin_cuantizar(n)=mod(pi+angle(ci(v,u))-phi0,2*pi)-pi;
        end
        series.fase_multiplicativa_ideal=zeros(N,1);
    end
    for f=1:3
        temporal=filtrosTemporales{f}(delta,1/fs,3/fs);
        for n=1:N
            suave=AmplitudeWeightedBlur(temporal(:,:,n),amplitud(:,:,n)+eps,sigma);
            series.filtrada(n,f)=temporal(v,u,n); series.suavizada(n,f)=suave(v,u);
            series.fase_anadida(n,f)=alpha*suave(v,u);
            if f==1 && n==ejemplo
                mapas.filtrada=temporal(:,:,n); mapas.suavizada=suave;
                mapas.banda_salida=real(coefEjemplo.*exp(1i*alpha*suave));
            end
        end
        clear temporal suave;
    end
    meta=struct('fuente',fuente,'alpha',alpha,'fs',fs,'bandaHz',[1 3], ...
        'sigma',sigma,'piramide','octave','orientaciones',4,'candidatos',candidatos, ...
        'amplitudesReferencia',amplitudes,'bandaSeleccionada',j,'puntoOriginal',puntos(caso,:), ...
        'puntoBanda',punto,'tamanoBanda',[h w],'instanteMapa',series.tiempo(ejemplo), ...
        'etiquetasFiltros',{etiquetas});
    save(fullfile(datos,sprintf('etapas_pvm_video%d.mat',caso)),'series','mapas','meta','-v7.3');
    redibujar_etapas(caso);
    fprintf('ETAPAS video%d banda%d ampRef=%.6g maxFase=%.6g rad\n', ...
        caso,j,amplitudes(ganador),max(abs(series.fase_envuelta)));
end
end
function c=construir(F,j,recortes,indices)
c=ifft2(ifftshift(recortes{j}.*F(indices{j,1},indices{j,2})));
end
