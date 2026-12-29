function testReducirVideo()
% Prueba de archivos y controles en una carpeta temporal, sin magnificación.
    carpeta = tempname;
    mkdir(carpeta);
    limpiar = onCleanup(@() rmdir(carpeta,'s'));
    entrada = fullfile(carpeta,'entrada.avi');
    escritor = VideoWriter(entrada,'Uncompressed AVI');
    escritor.FrameRate = 24;
    open(escritor);
    for k = 1:48
        writeVideo(escritor,repmat(uint8(20 + 4*k),[96 128 3]));
    end
    close(escritor);

    salida = fullfile(carpeta,'tramo.mp4');
    p = vmmReducirVideo(entrada,salida,0.5,1.5,65,95);
    assert(p.omitir == 12 && p.cuadros == 24);
    comprobar(salida,64,48,13:36);
    resto = fullfile(carpeta,'resto.avi');
    vmmReducirVideo(entrada,resto,1.25,2,500,95);
    comprobar(resto,128,96,31:48);
    fprintf('MP4 y AVI con fps, cuadros consecutivos y dimensiones correctos.\n');

    datos = struct('Width',1920,'Height',1080,'FrameRate',30,'Duration',60);
    p = vmmPlanReduccion(datos,0.21,1.19,480);
    assert(p.omitir == 7 && p.cuadros == 28 && p.ancho == 480 && p.alto == 270);
    for tiempos = {[-1 1],[1 1],[1 0],[0 61],[NaN 1],[0 Inf]}
        t = tiempos{1};
        esperarError(@() vmmPlanReduccion(datos,t(1),t(2),480),'VM:TramoInvalido');
    end
    esperarError(@() vmmPlanReduccion(datos,0,0.05,480),'VM:TramoCorto');
    esperarError(@() vmmPlanReduccion(datos,0,5,15.5),'VM:AnchoInvalido');
    esperarError(@() vmmReducirVideo(entrada,entrada,0,1,64,95),'VM:DestinoOcupado');
    esperarError(@() vmmReducirVideo(entrada,salida,0,1,64,95),'VM:DestinoOcupado');
    cancelar = fullfile(carpeta,'cancelar.avi');
    esperarError(@() vmmReducirVideo(entrada,cancelar,0,1,64,95,@(f,~) f>0),'VM:Cancelado');
    assert(numel(dir(fullfile(carpeta,'*.avi'))) == 2 && ~isfile(cancelar));
    comprobar(entrada,128,96,1:48);
    fprintf('Validaciones, cancelación sin residuos y protección de originales correctas.\n');
    probarPredeterminados(entrada,carpeta);
    probarInterfaz(entrada,carpeta);
    clear limpiar
end

function probarPredeterminados(corto,carpeta)
    largo = fullfile(carpeta,'largo.avi');
    escritor = VideoWriter(largo,'Motion JPEG AVI');
    escritor.FrameRate = 2;
    open(escritor);
    for k = 1:40
        writeVideo(escritor,repmat(uint8(k),[360 640 3]));
    end
    close(escritor);
    d = gui_reducir_video('',carpeta,[],false,'off');
    cerrar = onCleanup(@() delete(d));
    verificarValores(d,15,480);
    cambiar(d,'EntradaReduccion',largo);
    verificarValores(d,15,480);
    destino = findall(d,'Tag','SalidaReduccion');
    archivo = destino.Value;
    cambiar(d,'InicioSegundos',2);
    cambiar(d,'FinSegundos',7);
    cambiar(d,'AnchoMaximo',320);
    cambiar(d,'CalidadVideo',70);
    cambiar(d,'FormatoReduccion','.avi');
    assert(endsWith(destino.Value,'.avi'));
    pulsar(d,'Restablecer valores');
    verificarValores(d,15,480);
    assert(strcmp(destino.Value,archivo) && ~isfile(archivo));
    cambiar(d,'CalidadVideo',80);
    cambiar(d,'FormatoReduccion','.avi');
    cambiar(d,'EntradaReduccion',corto);
    verificarValores(d,2,128);
    cambiar(d,'FinSegundos',1);
    pulsar(d,'Restablecer valores');
    verificarValores(d,2,128);
    fprintf('Valores iniciales y restablecimiento correctos con videos de 20 s y 2 s.\n');
end

function verificarValores(d,fin,ancho)
    assert(findall(d,'Tag','InicioSegundos').Value == 0);
    assert(findall(d,'Tag','FinSegundos').Value == fin);
    assert(findall(d,'Tag','AnchoMaximo').Value == ancho);
    assert(findall(d,'Tag','CalidadVideo').Value == 95);
    assert(strcmp(findall(d,'Tag','FormatoReduccion').Value,'.mp4'));
end

function comprobar(archivo,ancho,alto,indices)
    lector = VideoReader(archivo);
    assert(lector.Width == ancho && lector.Height == alto && abs(lector.FrameRate-24) < 1e-3);
    for k = indices
        cuadro = readFrame(lector);
        assert(abs(mean(double(cuadro(:))) - (20 + 4*k)) < 2,'Cuadro incorrecto en %d.',k);
    end
    assert(~hasFrame(lector));
end

function esperarError(accion,id)
    try
        accion();
    catch fallo
        if ~strcmp(fallo.identifier,id), rethrow(fallo); end
        return
    end
    error('No se produjo el error %s.',id);
end

function probarInterfaz(entrada,carpeta)
    fig = gui_magnification('off',carpeta);
    cerrar = onCleanup(@() delete(fig));
    grupo = findall(fig,'Type','uitabgroup');
    for tab = grupo.Children'
        grupo.SelectedTab = tab;
        d = abrirReductor(fig);
        boton = findall(d,'Text','Guardar y usar');
        assert(isscalar(boton) && strcmp(boton.Enable,'off'));
        cambiar(d,'EntradaReduccion',['"' entrada '"']);
        cambiar(d,'FinSegundos',0);
        assert(strcmp(boton.Enable,'off'));
        pulsar(d,'Hasta el final');
        cambiar(d,'InicioSegundos',0.5);
        cambiar(d,'FinSegundos',1.5);
        cambiar(d,'AnchoMaximo',64);
        cambiar(d,'FormatoReduccion','.avi');
        assert(strcmp(boton.Enable,'on'));
        destino = findall(d,'Tag','SalidaReduccion');
        archivo = destino.Value;
        assert(~isfile(archivo));
        [~,base,ext] = fileparts(archivo);
        assert(isscalar(findall(d,'Text',['Archivo de salida    ·    ' base ext])));
        pulsar(d,'Guardar y usar');
        assert(~isvalid(d) && isfile(archivo));
        comprobar(archivo,64,48,13:36);
        assert(isscalar(findall(tab,'Type','uieditfield','Value',archivo)));
        ampliar=findall(tab,'Tag','AmpliarVideosVM');
        play=findall(tab,'Tag','ReproducirVistaVM');
        assert(strcmp(ampliar.Enable,'on') && strcmp(play.Enable,'on'));
        ampliar.ButtonPushedFcn(ampliar,[]);
        vista=findall(fig,'Tag','VistaVideosVM');
        assert(isscalar(vista) && isempty(findall(vista,'Tag','SeleccionVistaVM')));
        img=findall(vista,'Type','image');
        inicial=img.CData;
        play.ButtonPushedFcn(play,[]);
        reloj=tic;
        while toc(reloj)<5
            pause(.08);
            img=findall(vista,'Type','image');
            if ~isequal(inicial,img.CData), break; end
        end
        play.ButtonPushedFcn(play,[]);
        assert(~isequal(inicial,img.CData),'El original no avanzó.');
        actual=img.CData;
        fig.WindowKeyPressFcn(fig,struct('Key','escape'));
        assert(isequal(img.CData,actual) && isequal(ancestor(play,'uitab'),tab));
        fs = findall(tab,'Type','uinumericeditfield','Value',24);
        assert(isscalar(fs));
        fs.Value = 1000;
        d = abrirReductor(fig);
        origen = findall(d,'Tag','EntradaReduccion');
        assert(strcmp(origen.Value,archivo));
        pulsar(d,'Ancho original');
        cambiar(d,'FinSegundos',0.5);
        pulsar(d,'Guardar y usar');
        assert(~isvalid(d) && fs.Value == 1000);
        fprintf('Carga en %s y conservación de F_s correctas.\n',tab.Title);
    end
end

function d = abrirReductor(fig)
    pulsar(fig,'Reducir video');
    d = findall(groot,'Tag','ReducirVideo');
    % uiprogressdlg requiere una figura visible incluso en la prueba por lotes.
    d.Position(1:2) = [-2000 -2000];
    d.Visible = 'on';
    drawnow;
end

function pulsar(fig,texto)
    boton = findall(fig,'Type','uibutton','Text',texto);
    boton.ButtonPushedFcn(boton,[]);
end

function cambiar(fig,tag,valor)
    campo = findall(fig,'Tag',tag);
    campo.Value = valor;
    campo.ValueChangedFcn(campo,[]);
end
