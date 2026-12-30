function descripcion=pvm1080(fuente,destino,f,avance,maxGrupo)
% PVM por bloques de series completas y grupos de bandas consecutivas.
% La pila de FFT de entrada se sustituye por lecturas de la misma fuente.
% Para la salida real basta el semiespectro de su proyección hermítica.
    v=VideoReader(fuente);
    h=v.Height; w=v.Width; fps=v.FrameRate; clear v
    assert(mod(h,2)==0 && mod(w,2)==0)
    n=f.n;
    [filt,idx]=mascaras(h,w);
    bytes=24*2^20;
    libre=double(java.io.File(tempdir).getUsableSpace());
    reserva=5e9;
    if isfield(f,'reserva'), reserva=max(reserva,f.reserva); end
    acumulado=8*h*(w/2+1)*n;
    volumen=cellfun(@numel,filt(1:end-1))*4*n;
    if nargin<5, maxGrupo=Inf; end
    if sum(volumen)+reserva<=libre && isinf(maxGrupo)
        grupos={1:numel(volumen)};
        estimado=sum(volumen);
    else
        cupo=libre-reserva-acumulado;
        assert(max(volumen)<=cupo,'PVM:Espacio', ...
            'Faltan %.2f GB para poder procesar esta toma con una banda por grupo.',(max(volumen)-cupo)/1e9);
        grupos={}; inicio=1; estimado=0;
        while inicio<=numel(volumen)
            cuantos=min(maxGrupo,nnz(cumsum(volumen(inicio:end))<=cupo));
            g=inicio:inicio+cuantos-1;
            grupos{end+1}=g;
            inicio=g(end)+1;
            estimado=max(estimado,sum(volumen(g))+acumulado);
        end
    end
    fprintf('PVM %d grupos, %.3f GB de pilas.\n',numel(grupos),estimado/1e9);
    parcial=[];
    if numel(grupos)>1
        parcial=vmPilaRGB([h,w/2+1],'single',true,bytes);
    end
    for j=1:numel(grupos)
        g=grupos{j};
        % El sistema puede tardar en liberar la pila del grupo anterior.
        comprobarDisco(sum(volumen(g))+(j==1 && numel(grupos)>1)*acumulado+2.5e9);
        avisar=@(x,txt) avance((j-1+x)/numel(grupos),sprintf('PVM grupo %d/%d %s',j,numel(grupos),txt));
        procesarGrupo(fuente,destino,f,filt,idx,g,h,w,fps,bytes,parcial,j==1,j==numel(grupos),avisar)
    end
    descripcion=struct('motor','PVM FIRWindowBP','sigma',3,'piramide','octave','orientaciones',4, ...
        'bytesBloque',bytes,'bandasPorGrupo',cellfun(@numel,grupos),'bytesPilas',estimado);
end

function comprobarDisco(minimo)
    ubicacion=java.io.File(tempdir);
    libre=double(ubicacion.getUsableSpace());
    if libre>=minimo, return; end
    fprintf('PVM en espera. %.2f GB libres, %.2f GB necesarios.\n',libre/1e9,minimo/1e9);
    reloj=tic;
    while libre<minimo && toc(reloj)<600
        pause(10);
        libre=double(ubicacion.getUsableSpace());
    end
    assert(libre>=minimo,'PVM:Espacio','Espacio insuficiente en temporales. %.2f GB disponibles.',libre/1e9);
    fprintf('PVM reanudado con %.2f GB libres.\n',libre/1e9);
end

function [filt,idx]=mascaras(h,w)
    % getFilters([h w],2.^(0:-1:-ht),4), una máscara a la vez.
    [ang,rad]=getPolarGrid([h w]);
    ht=maxSCFpyrHt(zeros(h,w,'single'));
    filt=cell(4*ht+1,1); idx=cell(4*ht+1,2);
    [~,lo]=getRadialMaskPair(1,rad,1);
    k=0;
    for nivel=1:ht
        [hi,sig]=getRadialMaskPair(2^(-nivel),rad,1);
        anillo=hi.*lo;
        for o=1:4
            k=k+1;
            b=anillo.*getAngleMask(o,4,ang)/2;
            pos=getIDXFromFilter(b);
            idx(k,:)=reshape(pos,1,2);
            filt{k}=single(b(pos{1},pos{2}));
        end
        lo=sig;
    end
    pos=getIDXFromFilter(lo); idx(end,:)=reshape(pos,1,2);
    filt{end}=lo(pos{1},pos{2});
end

function procesarGrupo(fuente,destino,f,filt,idx,g,h,w,fps,bytes,parcial,primero,ultimo,avisar)
    n=f.n;
    construir=@(s,l) ifft2(ifftshift(filt{l}.*s(idx{l,1},idx{l,2})));
    pilas=cell(1,numel(g)); ref=cell(size(pilas));
    for i=1:numel(g)
        pilas{i}=vmPilaRGB(fliplr(size(filt{g(i)})),'single',false,bytes);
    end
    v=VideoReader(fuente);
    for t=1:n
        if mod(t-1,8)==0, comprobarDisco(2.5e9); end
        p=rgb2ntsc(im2single(readFrame(v)));
        s=single(fftshift(fft2(p(:,:,1))));
        for i=1:numel(g)
            a=angle(construir(s,g(i)));
            if t==1, ref{i}=a; end
            delta=single(mod(pi+a-ref{i},2*pi)-pi);
            pilas{i}.guardar(t,delta.');
        end
        if mod(t,10)==0 || t==n, avisar(.35*t/n,'fase'); end
    end
    assert(~hasFrame(v));
    clear v p s a delta ref
    trans=@(x) permute(x,[2 1 3]);
    filtrar=@(x) trans(FIRWindowBP(trans(x),f.banda(1)/f.fs,f.banda(2)/f.fs));
    for i=1:numel(g)
        comprobarDisco(2.5e9);
        pilas{i}.filtrar(filtrar,size(filt{g(i)},2));
        avisar(.35+.15*i/numel(g),'FIR');
    end
    v=VideoReader(fuente);
    if ultimo
        [~,~,ext]=fileparts(destino);
        if strcmpi(ext,'.avi'), perfil='Motion JPEG AVI'; else, perfil='MPEG-4'; end
        out=VideoWriter(destino,perfil); out.FrameRate=fps; out.Quality=95;
        open(out); cerrar=onCleanup(@() close(out));
    end
    ry=[1 h:-1:2]; rx=[1 w:-1:w/2+1]; iz=1:w/2+1;
    for t=1:n
        if mod(t-1,8)==0, comprobarDisco(2.5e9); end
        p=rgb2ntsc(im2single(readFrame(v)));
        s=single(fftshift(fft2(p(:,:,1))));
        z=complex(zeros(h,w,'single'));
        for i=1:numel(g)
            l=g(i);
            ori=construir(s,l);
            cambio=pilas{i}.leer(t).';
            cambio=AmplitudeWeightedBlur(cambio,abs(ori)+eps,3);
            modulado=exp(1i*(f.alpha*cambio)).*ori;
            iy=idx{l,1}; ix=idx{l,2};
            z(iy,ix)=z(iy,ix)+2*(filt{l}.*fftshift(fft2(modulado)));
        end
        if ultimo
            iy=idx{end,1}; ix=idx{end,2};
            z(iy,ix)=z(iy,ix)+s(iy,ix).*filt{end}.^2;
        end
        if primero && ultimo
            p(:,:,1)=real(ifft2(ifftshift(z)));
        else
            z=ifftshift(z);
            mitad=(z(:,iz)+conj(z(ry,rx)))/2;
            if ~primero, mitad=mitad+parcial.leer(t); end
            if ultimo
                p(:,:,1)=real(ifft2([mitad conj(mitad(ry,w/2:-1:2))]));
            else
                parcial.guardar(t,mitad);
            end
        end
        if ultimo
            rgb=im2uint8(ntsc2rgb(p));
            if isfield(f,'medirRGB'), f.medirRGB(rgb); end
            writeVideo(out,rgb);
        end
        if mod(t,10)==0 || t==n, avisar(.50+.50*t/n,'sintesis'); end
    end
    assert(~hasFrame(v));
end
