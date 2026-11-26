function crear_paneles_video
%CREAR_PANELES_VIDEO Comparaciones sincronizadas de entrada y siete salidas.
% Ejecutar despues de ejecutar_comparacion. Nunca altera las entradas.
% Se muestran t=2:1/30:8 s (181 cuadros), ROI 121:280 ampliada 2x nearest.
% EVM Ideal comienza en el segundo cuadro original: indice salida=30*t.
% Los otros siete paneles usan indice=30*t+1. No se corrige el desfase
% interno entre original y componente filtrada propio de EVM Ideal.
root=fileparts(fileparts(mfilename('fullpath')));
out=fullfile(root,'Desarrollo');
if ~isfolder(fullfile(out,'figuras')), mkdir(fullfile(out,'figuras')); end
if ~isfolder(fullfile(out,'videos')), mkdir(fullfile(out,'videos')); end
headerFolder=fullfile(out,'datos','encabezados_panel');
if ~isfolder(headerFolder), mkdir(headerFolder); end
sources={'video_barra_horizontal','video_rectangulo_vertical','video_circulo_brillo'};
shortNames={'barra','rectangulo','brillo'};
methods={'Entrada','EVM_Ideal','EVM_Butterworth','EVM_IIR','PVM_FIRWindowBP', ...
    'PVM_differenceOfButterworths','PVM_differenceOfIIR','Riesz_Butterworth'};
labels={'Entrada','EVM Ideal','EVM BW','EVM IIR','PVM FIR','PVM BW','PVM IIR','Riesz BW'};
headers=cell(1,8);
for m=1:8
    headers{m}=makeHeader(labels{m},fullfile(headerFolder,[methods{m} '.png']));
end
fps=30; times=(60:240)/fps;
[~,contactIndex]=min(abs(times-2.125));
for v=1:3
    paths=cell(1,8);
    paths{1}=fullfile(root,'Data',[sources{v} '.avi']);
    for m=2:8, paths{m}=fullfile(out,'videos',sources{v},[methods{m} '.avi']); end
    for m=1:8, assert(isfile(paths{m}),'Falta video terminado: %s',paths{m}); end
    target=fullfile(out,'videos',['comparacion_' shortNames{v} '.mp4']);
    fprintf('CREANDO PANELES: %s\n',shortNames{v});
    try
        writer=VideoWriter(target,'MPEG-4'); writer.FrameRate=fps; writer.Quality=95;
        open(writer);
    catch err
        warning('Paneles:MPEG4','MPEG-4 no disponible (%s). Se usa Motion JPEG AVI.',err.message);
        target=fullfile(out,'videos',['comparacion_' shortNames{v} '.avi']);
        writer=VideoWriter(target,'Motion JPEG AVI'); writer.FrameRate=fps; writer.Quality=95;
        open(writer);
    end
    writerCleanup=onCleanup(@()close(writer));
    readers=cell(1,8);
    for m=1:8
        readers{m}=VideoReader(paths{m});
        assert(abs(readers{m}.FrameRate-fps)<1e-6,'Tasa de cuadros inesperada');
        firstIndex=61-double(m==2);
        for k=1:firstIndex-1, assert(hasFrame(readers{m})); readFrame(readers{m}); end
    end
    for n=1:numel(times)
        panel=zeros(704,1280,3,'uint8');
        for m=1:8
            assert(hasFrame(readers{m}),'Salida demasiado corta: %s',paths{m});
            frame=readFrame(readers{m});
            if size(frame,3)==1, frame=repmat(frame,[1 1 3]); end
            assert(isa(frame,'uint8') && size(frame,1)==400 && size(frame,2)==400);
            roi=frame(121:280,121:280,:);
            % Repeticion exacta de pixeles: no ajusta brillo ni interpola bordes.
            enlarged=roi(repelem(1:160,2),repelem(1:160,2),:);
            tile=cat(1,headers{m},enlarged);
            row=floor((m-1)/4); column=mod(m-1,4);
            panel(row*352+(1:352),column*320+(1:320),:)=tile;
        end
        writeVideo(writer,panel);
        if n==contactIndex
            imagePath=fullfile(out,'figuras',sprintf('panel_video%d.png',v));
            imwrite(panel,imagePath);
            fig=figure('Visible','off','Color','w','Units','pixels','Position',[20 20 1280 704]);
            ax=axes(fig,'Position',[0 0 1 1]); image(ax,panel); axis(ax,'image','off');
            exportgraphics(ax,fullfile(out,'figuras',sprintf('panel_video%d.pdf',v)), ...
                'ContentType','image','Resolution',150);
            close(fig);
        end
    end
    clear writerCleanup;
    verification=VideoReader(target); count=0;
    while hasFrame(verification), f=readFrame(verification); count=count+1; end
    assert(count==181 && verification.FrameRate==fps && isequal(size(f),[704 1280 3]));
    fprintf('PANELES TERMINADOS: %s, %d cuadros, 1280x704, 30fps\n',target,count);
end
fid=fopen(fullfile(out,'datos','paneles_descripcion.txt'),'w','n','UTF-8');
fprintf(fid,'%s\n','Orden por filas: Entrada | EVM Ideal | EVM BW | EVM IIR; PVM FIR | PVM BW | PVM IIR | Riesz BW.');
fprintf(fid,'%s\n','Todos los paneles usan tiempos de captura 2:1/30:8 s (181 cuadros), a 30 fps, sin audio.');
fprintf(fid,'%s\n','ROI 121:280 en ambas coordenadas (160x160) ampliada 2x por repeticion exacta; sin autoescalado de intensidad.');
fprintf(fid,'%s\n','Contactos PNG/PDF: t=64/30 s = 2.133333 s. El desfase interno de EVM Ideal no se corrige.');
fclose(fid);
end

function header=makeHeader(label,path)
fig=figure('Visible','off','Color',[.08 .10 .14],'Units','pixels','Position',[10 10 320 48]);
ax=axes(fig,'Position',[0 0 1 1],'Color',[.08 .10 .14]);
xlim(ax,[0 320]); ylim(ax,[0 32]); axis(ax,'off');
patch(ax,[0 320 320 0],[0 0 32 32],[.08 .10 .14],'EdgeColor','none');
text(ax,160,16,label,'HorizontalAlignment','center','VerticalAlignment','middle', ...
    'Interpreter','none','Color','white','FontName','Arial','FontSize',14,'FontWeight','bold');
exportgraphics(ax,path,'Resolution',96,'BackgroundColor',[.08 .10 .14]);
close(fig);
header=imread(path);
if size(header,3)==1, header=repmat(header,[1 1 3]); end
header=imresize(header,[32 320]);
assert(isequal(size(header),[32 320 3]));
end
