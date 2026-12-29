function vmmVistaVideos(fig,principal,videos,controles)
% Mover los paneles de reproducción a la vista grande sin reiniciar lectores.
% videos: uno o dos ejes de imagen o el mosaico. controles: botón y barra de tiempo.
if ~isempty(findall(fig,'Tag','VistaVideosVM')), return; end
estado=fig.WindowState;
teclado=fig.WindowKeyPressFcn;
raton=fig.WindowButtonDownFcn;
oscuro=[.035 .05 .07];
elementos=[videos controles];
origen=cell(size(elementos));
for k=1:numel(elementos)
    e=elementos{k};
    origen{k}={e.Parent,e.Layout.Row,e.Layout.Column};
end
doble=numel(videos)==2;
conBarra=numel(controles)==2;
alto=50+40*conBarra;
vista=uigridlayout(fig,[2 1],'Tag','VistaVideosVM','BackgroundColor',oscuro, ...
    'RowHeight',{'1x',alto},'Padding',[0 0 0 0],'RowSpacing',0);
try
    lienzo=uigridlayout(vista,[1 1],'Padding',[0 0 0 0], ...
        'BackgroundColor',oscuro,'ColumnSpacing',4,'RowSpacing',4);
    barra=uigridlayout(vista,[1 4],'BackgroundColor',[.89 .93 .96], ...
        'Padding',[10 7 10 7],'ColumnSpacing',8,'Tag','ControlesVistaVM');
    barra.Layout.Row=2;
    volver=uibutton(barra,'Text','Volver (Esc)','Tag','VolverVistaVM', ...
        'FontWeight','bold','ButtonPushedFcn',@restaurar);
    barra.ColumnWidth={106,172,'1x',154};
    volver.Layout.Column=1;
    trasladar(controles{1},barra,2);
    if conBarra
        barra.RowHeight={36,34};
        barra.RowSpacing=6;
        trasladar(controles{2},barra,1);
        controles{2}.Layout.Row=2;
        controles{2}.Layout.Column=[1 4];
    end
    if doble
        seleccion=uidropdown(barra,'Items',{'Ambos videos','Solo original','Solo procesado'}, ...
            'ValueChangedFcn',@distribuir,'Tag','SeleccionVistaVM');
        seleccion.Layout.Row=1; seleccion.Layout.Column=3;
    end
    ocultar=uibutton(barra,'Text','Solo video (H)','Tag','OcultarVistaVM', ...
        'Tooltip','Pulse H o haga clic en el video para recuperar la barra. Esc vuelve a la interfaz.', ...
        'ButtonPushedFcn',@alternarBarra);
    ocultar.Layout.Row=1; ocultar.Layout.Column=numel(barra.ColumnWidth);
    zonas=cell(size(videos));
    for k=1:numel(videos)
        zonas{k}=uigridlayout(lienzo,[1 1],'Padding',[0 0 0 0],'BackgroundColor',oscuro);
        trasladar(videos{k},zonas{k},1);
    end
    principal.Visible='off';
    fig.WindowKeyPressFcn=@tecla;
    fig.WindowButtonDownFcn=@pulsar;
    fig.WindowState='fullscreen';
    distribuir();
catch err
    restaurar();
    rethrow(err)
end

    function distribuir(~,~)
        if ~doble, return; end
        ambos=strcmp(seleccion.Value,'Ambos videos');
        zonas{1}.Visible=~strcmp(seleccion.Value,'Solo procesado');
        zonas{2}.Visible=~strcmp(seleccion.Value,'Solo original');
        % En pantallas estrechas dos imágenes apiladas aprovechan mejor la altura.
        imagen=findobj(videos{1},'Type','image');
        apilar=~isempty(imagen) && fig.Position(3)/max(1,fig.Position(4)) < ...
            size(imagen(1).CData,2)/size(imagen(1).CData,1);
        zonas{2}.Layout.Row=1; zonas{2}.Layout.Column=1;
        lienzo.RowHeight={'1x'}; lienzo.ColumnWidth={'1x'};
        if ambos && apilar
            lienzo.RowHeight={'1x','1x'};
            zonas{2}.Layout.Row=2;
        elseif ambos
            lienzo.ColumnWidth={'1x','1x'};
            zonas{2}.Layout.Column=2;
        end
    end
    function tecla(~,ev)
        switch ev.Key
            case 'escape', restaurar();
            case 'h', alternarBarra();
            case 'p', feval(controles{1}.ButtonPushedFcn,controles{1},[]);
        end
    end
    function pulsar(~,~)
        if strcmp(barra.Visible,'off'), alternarBarra(); end
    end
    function alternarBarra(~,~)
        if strcmp(barra.Visible,'on')
            barra.Visible='off'; vista.RowHeight={'1x',0};
        else
            vista.RowHeight={'1x',alto}; barra.Visible='on';
        end
    end
    function restaurar(~,~)
        if ~isvalid(vista), return; end
        fig.WindowKeyPressFcn=teclado;
        fig.WindowButtonDownFcn=raton;
        for q=1:numel(elementos)
            destino=origen{q};
            elemento=elementos{q};
            elemento.Parent=destino{1};
            elemento.Layout.Row=destino{2}; elemento.Layout.Column=destino{3};
        end
        delete(vista);
        principal.Visible='on';
        fig.WindowState=estado;
    end
end

function trasladar(elemento,contenedor,col)
elemento.Parent=contenedor;
elemento.Layout.Row=1;
elemento.Layout.Column=col;
end
