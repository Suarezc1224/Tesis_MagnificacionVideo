function pvmFPS(f,fuente,archivos,alphas)
% phaseAmplify en octavas, sin atenuación ni complementos.
% Una pila temporal por bloques de cuadros, compartida por todas las ganancias.
h=f.alto; w=f.ancho; n=f.periodo; grupo=25;
assert(mod(n,grupo)==0);
ht=maxSCFpyrHt(zeros(h,w));
[H,idx]=getFilterIDX(getFilters([h w],2.^(0:-1:-ht),4));
bandas=2:numel(H)-1; offsets=cumsum([0;cellfun(@numel,reshape(H(bandas),[],1))]);
m=offsets(end); pos=cell(size(H)); ref=pos;
for l=bandas, pos{l}=offsets(l-1)+1:offsets(l); end
construir=@(s,l) ifft2(ifftshift(H{l}.*s(idx{l,1},idx{l,2})));
respuesta=firPeriodico(f);
tmp=[tempname '.fase']; fid=fopen(tmp,'w+b'); assert(fid>0);
fin=onCleanup(@() liberar(fid,tmp));
assert(double(java.io.File(tempdir).getUsableSpace())>4*n*m+4e9);
fprintf('PVM %d bandas, %.2f GB de fase\n',numel(bandas),4*n*m/1e9);
v=VideoReader(char(fuente));
bloque=zeros(m,grupo,'single');
for j=1:grupo:n
    for a=1:grupo
        p=rgb2ntsc(im2single(readFrame(v)));
        s=single(fftshift(fft2(p(:,:,1))));
        for l=bandas
            ang=angle(construir(s,l));
            if j==1 && a==1, ref{l}=ang; end
            fase=single(mod(pi+ang-ref{l},2*pi)-pi);
            bloque(pos{l},a)=fase(:);
        end
    end
    assert(fwrite(fid,bloque.','single')==m*grupo);
    if mod(j+grupo-1,250)==0, fprintf('PVM fase %d/%d\n',j+grupo-1,n); end
end
assert(ftell(fid)==m*n*4);
clear v bloque ref
% Transformadas sobre el tiempo completo, sin cortes entre bloques.
paso=min(16384,max(1,floor(16*2^20/(4*n))));
for i=1:paso:m
    q=min(m-i+1,paso);
    x=zeros(n,q,'single');
    for j=1:grupo:n
        assert(fseek(fid,4*((j-1)*m+(i-1)*grupo),'bof')==0);
        x(j:j+grupo-1,:)=fread(fid,[grupo q],'*single');
    end
    x=real(ifft(fft(x,[],1).*respuesta,[],1));
    for j=1:grupo:n
        assert(fseek(fid,4*((j-1)*m+(i-1)*grupo),'bof')==0);
        assert(fwrite(fid,x(j:j+grupo-1,:),'single')==grupo*q);
    end
    if mod((i-1)/paso,100)==0, fprintf('PVM FIR %d/%d\n',i+q-1,m); end
end
clear x
assert(fseek(fid,0,'bof')==0);
v=VideoReader(char(fuente));
out=cell(size(alphas)); cierres=out;
for k=1:numel(alphas)
    wr=VideoWriter(char(archivos(k)),'Motion JPEG AVI');
    wr.FrameRate=f.fs; wr.Quality=95; open(wr);
    cierres{k}=onCleanup(@() close(wr)); out{k}=wr;
end
for j=1:grupo:n
    bloque=fread(fid,[grupo m],'*single');
    assert(numel(bloque)==grupo*m);
    for a=1:grupo
        p=rgb2ntsc(im2single(readFrame(v)));
        s=single(fftshift(fft2(p(:,:,1))));
        z=complex(zeros(h,w,numel(alphas),'single'));
        for l=bandas
            c=construir(s,l);
            d=reshape(bloque(a,pos{l}),size(c));
            d=AmplitudeWeightedBlur(d,abs(c)+eps,3);
            iy=idx{l,1}; ix=idx{l,2};
            for k=1:numel(alphas)
                modulado=exp(1i*(alphas(k)*d)).*c;
                z(iy,ix,k)=z(iy,ix,k)+2*(H{l}.*fftshift(fft2(modulado)));
            end
        end
        iy=idx{end,1}; ix=idx{end,2};
        for k=1:numel(alphas)
            z(iy,ix,k)=z(iy,ix,k)+s(iy,ix).*H{end}.^2;
            p(:,:,1)=real(ifft2(ifftshift(z(:,:,k))));
            rgb=im2uint8(ntsc2rgb(p));
            if isfield(f,'medirRGB'), f.medirRGB(rgb,alphas(k)); end
            writeVideo(out{k},rgb);
        end
    end
    if mod(j+grupo-1,100)==0, fprintf('PVM síntesis %d/%d\n',j+grupo-1,n); end
end
clear cierres out fin
end

function respuesta=firPeriodico(f)
n=f.n; P=f.periodo; orden=2*floor((n-1)/2); radio=orden/2;
c=fir1(orden,2*[f.baja f.alta]/f.fs,hamming(orden+1));
kernel=zeros(n,1); kernel(mod(-radio:radio,n)+1)=c;
resp=fft(kernel); respuesta=resp(1:n/P:end);
% Una señal con todos los bins excitados contrasta el FIR con el del motor.
u=single(cos((0:P-1)'*0.15)+sin((0:P-1)'*0.047));
ref=FIRWindowBP(reshape(repmat(u,n/P,1),1,1,n),f.baja/f.fs,f.alta/f.fs);
err=max(abs(repmat(real(ifft(fft(u).*respuesta)),n/P,1)-ref(:)));
fprintf('Diferencia máxima de control FIR %.4g\n',err);
assert(err<1e-5);
end

function liberar(fid,tmp)
fclose(fid);
if isfile(tmp), delete(tmp); end
end
