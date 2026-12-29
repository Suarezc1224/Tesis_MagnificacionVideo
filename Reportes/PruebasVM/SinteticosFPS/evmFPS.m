function evmFPS(f,fuente,archivos,alphas)
% Misma conmutación lineal que Camara1080/evm1080. Compartir la proyección.
n=f.periodo; h=f.alto; w=f.ancho; m=h*w;
k=ceil(f.baja*n/f.fs-1e-10):floor(f.alta*n/f.fs+1e-10);
x=2*pi*(0:n-1)'*k/n; b=[cos(x) sin(x)];
assert(~isempty(k) && k(end)<n/2);
% Probar la proyección reducida contra la máscara con longitud completa.
u=sin((0:n-1)'*0.75)+b(:,1);
largo=repmat(u,f.n/n,1);
ref=ideal_bandpassing(reshape(largo,1,1,[]),3,f.baja,f.alta,f.fs);
assert(max(abs(reshape(ref(1:n),[],1)-b*(b'*u*2/n)),[],'all')<1e-9);
v=VideoReader(char(fuente)); paso=10; y=zeros(m,paso);
coef=zeros(m,size(b,2));
for j=1:paso:n
    js=j:min(n,j+paso-1);
    for i=1:numel(js)
        p=rgb2ntsc(im2double(readFrame(v)));
        y(:,i)=reshape(p(:,:,1),[],1);
    end
    for r=1:16384:m
        filas=r:min(r+16383,m);
        coef(filas,:)=coef(filas,:)+y(filas,1:numel(js))*b(js,:);
    end
end
clear v
% Ganancia de escala de amplify_spatial_lpyr_temporal_ideal, croma 0.
for a=1:numel(alphas)
    alpha=alphas(a);
    nuevo=zeros(size(coef));
    for l=1:size(coef,2)
        [z,ind]=buildLpyr(reshape(coef(:,l)*(2/n),h,w),'auto');
        lambda=hypot(h,w)/3;
        delta=16/8/(1+alpha);
        pos=numel(z);
        for nivel=size(ind,1):-1:1
            ix=pos-prod(ind(nivel,:))+1:pos;
            g=min(alpha,max(0,2*(lambda/delta/8-1)));
            if nivel==1 || nivel==size(ind,1), g=0; end
            z(ix)=z(ix)*g;
            pos=pos-numel(ix); lambda=lambda/2;
        end
        nuevo(:,l)=reshape(reconLpyr(z,ind),[],1);
    end
    v=VideoReader(char(fuente));
    out=VideoWriter(char(archivos(a)),'Motion JPEG AVI');
    out.FrameRate=f.fs; out.Quality=95; open(out);
    fin=onCleanup(@() close(out));
    for j=1:paso:n
        js=j:min(n,j+paso-1);
        y(:,1:numel(js))=nuevo*b(js,:)';
        for i=1:numel(js)
            p=rgb2ntsc(im2double(readFrame(v)));
            p(:,:,1)=p(:,:,1)+reshape(y(:,i),h,w);
            rgb=im2uint8(ntsc2rgb(p));
            if isfield(f,'medirRGB'), f.medirRGB(rgb,alpha); end
            writeVideo(out,rgb);
        end
        if mod(js(end),500)==0, fprintf('EVM a%d %d/%d\n',alpha,js(end),n); end
    end
    clear fin out v nuevo
end
end
