function [f,rgb,s,plantilla] = prepararCamara(a)
    f.archivo=char(a.archivo);
    cel=contains(f.archivo,'cel');
    if cel
        f.id=['M' f.archivo(1:2)];
    else
        f.id=f.archivo(1:5);
        if contains(f.archivo,'Trim'), f.id=[f.id 'T']; end
    end
    % Centro de estructura, eje de columna derecha (arriba y abajo),
    % altura del tablero superior y del extremo visible inferior, en vista 352x198.
    switch f.id
        case 'C0070', r=[178 203 202 16 185];
        case {'C0075','C0075T'}, r=[180 208 206 5 185];
        case 'C0077', r=[195 220 217 11 185];
        case {'C0078','C0078T'}, r=[207 233 228 11 185];
        case 'C0086', r=[178 204 200 13 188];
        case 'C0090', r=[182 208 204 13 188];
        case 'C0093', r=[181 206 209 23 188];
        case 'C0094', r=[171 193 200 23 188];
        case 'M75', r=[140 160 162 28 185];
        case 'M77', r=[160 181 179 6 168];
        case 'M78', r=[161 182 179 6 168];
        case 'M86', r=[134 157 155 43 183];
        case 'M90', r=[135 157 156 40 183];
        case 'M93', r=[155 177 176 54 187];
        case 'M94', r=[155 177 176 56 187];
        otherwise, error('Entrada no reconocida')
    end
    f.n=a.n_mp4;
    f.fps=a.fps_serie;
    if cel, f.fs=f.fps; else, f.fs=1000; end
    f.recorte=[round(r(1)*1920/352)-512+1 1 1024 1024];
    x=round((r(2:3)-r(1))*240/352+64.5);
    f.regiones=[x(1)-9 round(r(4)*240/352)+2 19 23; ...
        x(2)-9 min(104,round(r(5)*240/352)-23) 19 21; 105 42 18 32];
    v=VideoReader(fullfile('Data','Originales','CamaraPropia',f.archivo));
    assert(v.Width==1920 && v.Height==1080);
    rgb=zeros(128,128,3,f.n,'uint8');
    fondo=zeros(144*256,f.n,'single');
    j=f.recorte(1)+(0:1023);
    k=0;
    while hasFrame(v)
        p=readFrame(v); k=k+1;
        b=single(p(329:584,j(833:976),:));
        fondo(:,k)=reshape(.299*b(:,:,1)+.587*b(:,:,2)+.114*b(:,:,3),[],1);
        bloque=reshape(p(1:1024,j,:),8,128,8,128,3);
        rgb(:,:,:,k)=reshape(uint8(sum(sum(bloque,1),3)/64),128,128,3);
    end
    assert(k==f.n);
    f.luzNativa=mean(fondo,'all');
    fondo=fondo-mean(fondo,1);
    f.ruidoNativo=double(sqrt(mean(diff(fondo,1,2).^2,'all')/2));
    clear fondo
    [s,plantilla]=senalCamara(rgb,f);
    f.gradienteX=[plantilla(1).grad(1) plantilla(2).grad(1)];
    f.ruido=sqrt(mean(s.varPaso(2:end)));
    f.sigma=0;
    if f.ruidoNativo>=3 || f.ruido>=1.5
        f.sigma=min(5,max(1,round(f.ruido*2)/2));
    end
    % Buscar un máximo en la entrada, sin usar las salidas.
    t=1+(floor(.1*k):k-1-floor(.1*k));
    z=detrend(s.x(t));
    freq=(0:floor(numel(t)*4))'*f.fs/(8*numel(t));
    p=abs(fft(z.*hann(numel(t)),8*numel(t)));
    if cel, lim=[.6 14]; else, lim=[10 200]; end
    idx=find(freq>=lim(1) & freq<=lim(2));
    [~,imax]=max(p(idx));
    f.f0=freq(idx(imax));
    w=max(2*f.fs/k,.08*f.f0);
    f.banda=[max(f.fs/k,f.f0-w) min(.49*f.fs,f.f0+w)];
    f.alpha=4;
    f.inicio=t(1); f.fin=t(end);
    f.matlab=version;
end
