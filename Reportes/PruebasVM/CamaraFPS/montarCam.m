function montarCam(archivos,planes,a,d)
    carpeta=fullfile(d,sprintf('Comparativo_%d',a));
    if isfile(fullfile(carpeta,'datos.json')), assert(isfile(fullfile(carpeta,'video.mp4'))); return; end
    assert(~isfolder(carpeta))
    tmp=tempname; mkdir(tmp)
    destino=fullfile(tmp,'video.mp4');
    f=planes{end}; par=numel(planes)==2;
    nombres={'Original','EVM','PVM','Riesz'};
    x0=f.recorte(1)+8*(f.regiones(1,1)-1);
    y0=f.recorte(2)+8*(f.regiones(1,2)-1);
    xx=min(max(x0+76-196,1),1920-391)+(0:391);
    yy=min(max(y0+116-98,1),1080-195)+(0:195);
    panel=rotulo(f,a,par,nombres);
    if par
        % Guardar solo la fila reducida para no abrir ocho decodificadores a la vez.
        baja=zeros(424,400,3,4,planes{1}.n,'uint8');
        for j=1:4
            v=VideoReader(ruta(1,j));
            for k=1:planes{1}.n, baja(:,:,:,j,k)=vista(readFrame(v)); end
            assert(~hasFrame(v)); clear v
        end
    end
    lectores=cell(1,4);
    for j=1:4, lectores{j}=VideoReader(ruta(numel(planes),j)); end
    w=VideoWriter(destino,'MPEG-4'); w.Quality=95; w.FrameRate=f.fps;
    open(w); cerrar=onCleanup(@()close(w));
    iy=13:29:1080; ix=11:29:1920;
    control=zeros(numel(iy),numel(ix),3,f.n,'uint8');
    for t=1:f.n
        for j=1:4
            cols=212+(j-1)*424+(1:400);
            z=readFrame(lectores{j});
            if par
                k=1+floor((t-1)*30/1000);
                panel(145:568,cols,:)=baja(:,:,:,j,k);
                panel(597:1020,cols,:)=vista(z);
            else
                panel(236:460,cols,:)=imresize(z,[225 400]);
                panel(613:1004,cols,:)=imresize(z(yy,xx(97:296),:),2);
            end
        end
        panel(1048:1055,213:212+round(1672*t/f.n),:)=repmat(reshape(uint8([91 218 197]),1,1,3),8,round(1672*t/f.n));
        control(:,:,:,t)=panel(iy,ix,:);
        writeVideo(w,panel)
        if mod(t,50)==0, fprintf('Comparativo %d %d/%d\n',a,t,f.n); end
    end
    for j=1:4, assert(~hasFrame(lectores{j})); end
    clear lectores cerrar baja
    v=VideoReader(destino);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-f.fps)<.2)
    rms=zeros(f.n,1);
    for t=1:f.n
        z=readFrame(v);
        rms(t)=sqrt(mean((double(z(iy,ix,:))-double(control(:,:,:,t))).^2,'all'));
    end
    assert(~hasFrame(v) && max(rms)<18)
    info=struct('id',f.id,'alpha',a,'n',f.n,'fps',v.FrameRate,'doble',par,'maxRMS',max(rms));
    clear v
    h=fopen(fullfile(tmp,'datos.json'),'w'); assert(h>0)
    fprintf(h,'%s',jsonencode(info)); assert(fclose(h)==0)
    movefile(tmp,carpeta)
    fprintf('%s %s comparativo %d verificado\n',char(datetime('now')),f.id,a)

    function p=ruta(i,j)
        if j==1, p=archivos{i}; else
            p=fullfile(d,planes{i}.rama,sprintf('%s_%d',nombres{j},a),'video.mp4');
        end
    end
    function z=vista(im)
        z=zeros(424,400,3,'uint8');
        z(1:225,:,:)=imresize(im,[225 400]);
        z(229:424,5:396,:)=im(yy,xx,:);
    end
end

function panel=rotulo(f,a,par,nombres)
    lienzo=java.awt.image.BufferedImage(1920,1080,1);
    g=lienzo.createGraphics();
    g.setRenderingHint(java.awt.RenderingHints.KEY_TEXT_ANTIALIASING,java.awt.RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
    g.setColor(java.awt.Color.decode('#101E2D')); g.fillRect(0,0,1920,1080);
    g.setColor(java.awt.Color.decode('#193249')); g.fillRect(0,0,1920,85);
    blanco='#F3F7FB'; oro='#FFC26C'; verde='#5BDAC5';
    texto(['Cámara propia    /    ' f.id],35,55,34,blanco)
    texto(sprintf('α = %d',a),555,55,32,verde)
    texto(sprintf('%.2f – %.2f Hz',f.banda(1),f.banda(2)),790,55,27,blanco)
    for j=1:4, texto(nombres{j},365+(j-1)*424,128,28,blanco); end
    if par
        texto('Cámara lenta   ·   1 ms por cuadro   ·   25 fps',1260,54,26,blanco)
        texto('30 Hz',33,302,40,oro); texto('Derivada',35,350,23,oro)
        texto('Retención',35,390,22,blanco)
        texto('1000 Hz',25,752,37,verde)
        if endsWith(f.id,'T'), tipo='Inferida'; else, tipo='Captura'; end
        texto(tipo,35,803,24,verde); texto('Paso 1 ms',35,844,22,blanco)
        texto('Vista + detalle',25,1059,21,blanco)
    else
        texto(sprintf('Celular   ·   %.3f fps   ·   Reloj de archivo',f.fs),1260,54,26,blanco)
        texto('Escena',29,360,33,oro); texto('Detalle',29,803,33,verde)
    end
    argb=lienzo.getRGB(0,0,1920,1080,[],0,1920);
    bytes=reshape(typecast(argb(:),'uint8'),4,1920,1080);
    panel=permute(bytes([3 2 1],:,:),[3 2 1]); g.dispose();
    function texto(s,x,y,t,c)
        g.setFont(java.awt.Font('Segoe UI',1,t));
        g.setColor(java.awt.Color.decode(c)); g.drawString(char(s),x,y);
    end
end
