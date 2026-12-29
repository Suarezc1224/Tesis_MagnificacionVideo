function vmmMontajeComparativo(f,filas,destino)
% Un solo reloj de video. Cada mosaico usa exactamente el cuadro k de las cuatro fuentes.
    assert(~isfile(destino),'VMM:Existe','Ya existe el montaje %s.',destino);
    rutas=[string(f.Video);filas.AVI];
    lector=cell(1,4);
    for i=1:4
        lector{i}=VideoReader(char(rutas(i)));
        assert(abs(lector{i}.FrameRate-f.FPS)<.01 && lector{i}.Width==lector{1}.Width && ...
            lector{i}.Height==lector{1}.Height,'VMM:Desalineado','Los formatos no coinciden.');
    end
    w=lector{1}.Width; h=lector{1}.Height;
    escala=max(1,400/w);
    ancho=2*round(w*escala/2); alto=2*round(h*escala/2);
    margen=8; barra=40; titulo=48;
    W=2*ancho+3*margen; H=titulo+2*(alto+barra)+3*margen;
    fondo=uint8([13 30 48]);
    lienzo=repmat(reshape(fondo,1,1,3),H,W,1);
    modo=string(f.Magnificacion);
    if ismember('Canal',f.Properties.VariableNames), modo=modo+" "+f.Canal; end
    perfil='Sin complementos';
    if ismember('Filtro_Temporal',filas.Properties.VariableNames) && any(startsWith(filas.Filtro_Temporal,"Común"))
        perfil='Perfil histórico';
    end
    leyenda=sprintf('%s   /   %s     ·     %s     ·     %g a %g Hz     ·     Alfa %g', ...
        f.Escena,f.Descripcion,modo,f.Desde_Hz,f.Hasta_Hz,f.Alfa);
    lienzo(1:titulo,:,:)=rotulo(W,titulo,leyenda,perfil,[.12 .25 .36]);
    colores=[.23 .34 .44; .03 .35 .63; .70 .25 .08; .01 .41 .36];
    nombres=["Original";filas.Algoritmo];
    tiempos=["Referencia";compose("%.2f s",filas.Tiempo_Procesamiento_s)];
    columnas=cell(1,4); lineas=cell(1,4);
    for i=1:4
        x=margen+mod(i-1,2)*(ancho+margen);
        y=titulo+margen+floor((i-1)/2)*(alto+barra+margen);
        columnas{i}=x+(1:ancho);
        lineas{i}=y+barra+(1:alto);
        lienzo(y+(1:barra),columnas{i},:)=rotulo(ancho,barra,nombres(i),tiempos(i),colores(i,:));
    end
    writer=VideoWriter(char(destino),'MPEG-4');
    writer.FrameRate=lector{1}.FrameRate;
    writer.Quality=95;
    open(writer);
    cerrar=onCleanup(@() close(writer));
    comprobar=unique([1 ceil(f.Cuadros/2) f.Cuadros]);
    muestras=cell(size(comprobar));
    for k=1:f.Cuadros
        for i=1:4
            img=readFrame(lector{i});
            if size(img,3)==1, img=repmat(img,1,1,3); end
            if ancho~=w || alto~=h, img=imresize(img,[alto ancho],'bilinear'); end
            lienzo(lineas{i},columnas{i},:)=img;
        end
        if any(k==comprobar), muestras{k==comprobar}=lienzo; end
        writeVideo(writer,lienzo);
    end
    for i=1:4
        assert(~hasFrame(lector{i}),'VMM:Cuadros','Sobran cuadros en %s.',rutas(i));
    end
    clear cerrar
    video=VideoReader(char(destino));
    n=0;
    while hasFrame(video)
        img=readFrame(video); n=n+1;
        if any(n==comprobar)
            esperado=muestras{n==comprobar};
            for i=1:4
                dif=single(img(lineas{i},columnas{i},:))-single(esperado(lineas{i},columnas{i},:));
                assert(mean(abs(dif),'all')<12,'VMM:Panel', ...
                    'Revise el panel %d del cuadro %d del MP4.',i,n);
            end
        end
    end
    assert(n==f.Cuadros && video.Width==W && video.Height==H && abs(video.FrameRate-f.FPS)<.01, ...
        'VMM:Montaje','El MP4 no coincide con la referencia.');
end

function rgb=rotulo(w,h,izq,der,color)
    % Rasterizar solo las franjas, nunca el contenido de los videos.
    fig=figure('Visible','off','Units','pixels','Position',[1 1 w h], ...
        'Color',color,'InvertHardcopy','off','MenuBar','none','ToolBar','none');
    limpiar=onCleanup(@() delete(fig));
    ax=axes(fig,'Position',[0 0 1 1],'Visible','off','XLim',[0 w],'YLim',[0 h]);
    estilo={'Color','white','Interpreter','none','FontUnits','pixels', ...
        'FontName','Segoe UI','VerticalAlignment','middle'};
    b=text(ax,w-14,h/2,der,estilo{:},'HorizontalAlignment','right','FontSize',16);
    a=text(ax,14,h/2,izq,estilo{:},'FontWeight','bold','FontSize',19);
    while a.Extent(1)+a.Extent(3)>b.Extent(1)-12 && a.FontSize>10
        a.FontSize=a.FontSize-1;
    end
    rgb=print(fig,'-RGBImage','-r0');
    if size(rgb,1)~=h || size(rgb,2)~=w, rgb=imresize(rgb,[h w]); end
end
