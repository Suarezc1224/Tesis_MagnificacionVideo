function descripcion=evm1080(fuente,destino,f,avance)
% EVM de movimiento ideal. Se conmuta la proyección temporal y la pirámide
% lineal. Solo se filtra Y porque la atenuación de croma es cero.
    v=VideoReader(fuente);
    alto=v.Height; ancho=v.Width; pix=alto*ancho; n=f.n;
    % Misma máscara inclusiva del motor, pares de senos y cosenos reales.
    limites=f.banda(:)'*n/f.fs;
    tol=8*eps(max(1,abs(limites)));
    k=ceil(limites(1)-tol(1)):floor(limites(2)+tol(2));
    assert(~isempty(k) && min(k)>0 && max(k)<n/2)
    a=2*pi*(0:n-1)'*k/n;
    b=[cos(a) sin(a)];
    assert(max(abs(b*(2*b'/n)-squeeze(ideal_bandpassing(reshape(eye(n),n,1,n),3, ...
        f.banda(1),f.banda(2),f.fs))),[],'all')<1e-11)
    % Bloques de cuatro cuadros y bloques espaciales para el producto.
    paso=4; tam=2^16;
    planos=zeros(pix,paso);
    coef=zeros(pix,size(b,2));
    for primero=1:paso:n
        js=primero:min(n,primero+paso-1);
        for i=1:numel(js)
            p=rgb2ntsc(im2double(readFrame(v)));
            planos(:,i)=reshape(p(:,:,1),[],1);
        end
        for r=1:tam:pix
            ir=r:min(r+tam-1,pix);
            coef(ir,:)=coef(ir,:)+planos(ir,1:numel(js))*b(js,:);
        end
        avance(js(end)/(2*n),'EVM acumulacion temporal');
    end
    assert(~hasFrame(v))
    clear v p
    for q=1:size(coef,2)
        [z,ind]=buildLpyr(reshape(coef(:,q)*(2/n),alto,ancho),'auto');
        lambda=hypot(alto,ancho)/3;
        delta=16/8/(1+f.alpha);
        pos=numel(z);
        for l=size(ind,1):-1:1
            i=pos-prod(ind(l,:))+1:pos;
            g=min(f.alpha,max(0,2*(lambda/delta/8-1)));
            if l==1 || l==size(ind,1), g=0; end
            z(i)=z(i)*g;
            pos=pos-numel(i); lambda=lambda/2;
        end
        coef(:,q)=reshape(reconLpyr(z,ind),[],1);
    end
    clear z
    v=VideoReader(fuente);
    [~,~,ext]=fileparts(destino);
    if strcmpi(ext,'.avi'), perfil='Motion JPEG AVI'; else, perfil='MPEG-4'; end
    w=VideoWriter(destino,perfil); w.FrameRate=v.FrameRate; w.Quality=95;
    open(w); cerrar=onCleanup(@() close(w));
    for primero=1:paso:n
        js=primero:min(n,primero+paso-1);
        for r=1:tam:pix
            ir=r:min(r+tam-1,pix);
            planos(ir,1:numel(js))=coef(ir,:)*b(js,:)';
        end
        for i=1:numel(js)
            p=rgb2ntsc(im2double(readFrame(v)));
            p(:,:,1)=p(:,:,1)+reshape(planos(:,i),alto,ancho);
            rgb=im2uint8(min(max(ntsc2rgb(p),0),1));
            if isfield(f,'medirRGB'), f.medirRGB(rgb); end
            writeVideo(w,rgb);
            avance(.5+js(i)/(2*n),'EVM reconstruccion');
        end
    end
    assert(~hasFrame(v))
    descripcion=struct('motor','EVM ideal','lambda',16,'croma',0,'cuadros',paso, ...
        'pixeles',tam,'bins',k,'precision','double');
end
