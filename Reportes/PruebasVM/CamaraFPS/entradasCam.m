function [archivos,planes]=entradasCam(f,d)
    original=fullfile(pwd,'Data','Originales','CamaraPropia',f.archivo);
    v=VideoReader(original);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-f.fps)<.2)
    f.duracion=f.n/f.fs;
    if f.fs~=1000
        f.rama='celular'; archivos={original}; planes={f}; return
    end
    f.rama='Hz1000'; f.banda(2)=min(14,f.banda(2));
    b=f; b.fs=30; b.fps=30; b.rama='Hz30'; b.n=floor((f.n-1)*30/1000)+1;
    [W,b.respuesta]=pesos(f,b);
    alta=fullfile(tempdir,'alta.mj2');
    baja=fullfile(d,'Hz30.mj2'); tmp=fullfile(tempdir,'baja.mj2');
    generar=~isfile(baja);
    wa=VideoWriter(alta,'Archival'); wa.FrameRate=f.fps; open(wa);
    ca=onCleanup(@()close(wa));
    if generar
        wb=VideoWriter(tmp,'Archival'); wb.FrameRate=30; open(wb);
        cb=onCleanup(@()close(wb));
    end
    buf=cell(b.n,1); firmas=zeros(32,b.n,'int8'); sig=zeros(32,f.n,'int8');
    fin=max((1:f.n)'.*(W~=0),[],1);
    assert(all(diff(fin)>=0))
    for i=1:f.n
        rgb=readFrame(v); sig(:,i)=hashRGB(rgb); writeVideo(wa,rgb);
        x=single(rgb);
        for j=find(W(i,:)~=0)
            if isempty(buf{j}), buf{j}=zeros(size(x),'single'); end
            buf{j}=buf{j}+single(W(i,j))*x;
        end
        for j=find(fin==i)
            rgb=uint8(buf{j}); buf{j}=[]; firmas(:,j)=hashRGB(rgb);
            if generar, writeVideo(wb,rgb); end
        end
        if mod(i,25)==0 || i==f.n, fprintf('Archival %d/%d\n',i,f.n); end
    end
    assert(~hasFrame(v) && all(fin>0)); clear ca v x
    clear buf cb
    verificar(alta,f,sig)
    if generar
        verificar(tmp,b,firmas); movefile(tmp,baja);
    else
        verificar(baja,b,firmas);
    end
    archivos={baja,alta}; planes={b,f};
end

function [W,H]=pesos(f,b)
    W=zeros(f.n,b.n); t=(0:f.n-1)';
    for k=1:b.n
        centro=(k-1)*1000/30;
        p=ceil(centro-167):floor(centro+167);
        u=p-centro;
        w=sinc(.028*u).*besseli(0,6*sqrt(max(0,1-(u/167).^2)));
        i=(f.n-1)-abs(mod(p,2*(f.n-1))-(f.n-1));
        W(:,k)=accumarray(i(:)+1,w(:)/sum(w),[f.n 1]);
    end
    assert(max(abs(sum(W)-1))<1e-10)
    H=abs(exp(2i*pi*f.f0*t'/1000)*W);
end

function z=hashRGB(rgb)
    md=java.security.MessageDigest.getInstance('SHA-256');
    md.update(typecast(rgb(:),'int8')); z=md.digest();
end

function verificar(file,f,firmas)
    v=VideoReader(file);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-f.fps)<.01)
    for i=1:f.n
        assert(isequal(hashRGB(readFrame(v)),firmas(:,i)),'Entrada sin igualdad RGB8');
    end
    assert(~hasFrame(v)); fprintf('%s %d cuadros RGB8 verificados\n',f.rama,f.n);
end
