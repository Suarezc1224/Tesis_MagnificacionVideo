function testDenoiseISO(probarMotores)
% Verificación funcional local. Sin datos de cámara ni campaña de medición.
    if nargin < 1, probarMotores = false; end
    a = uint8([11 23 30 42 55; 11 12 31 41 51; 10 26 32 35 58]);
    rgb = cat(3,a,255-a,zeros(size(a),'uint8'));
    assert(isequal(vmmDenoiseISO(rgb,0),rgb));
    for sigma = [3 6 10]
        y = vmmDenoiseISO(rgb,sigma);
        for c = 1:3
            for i = 1:3
                for j = 1:5
                    x = double(rgb(max(1,min(3,i+(-1:1))),max(1,min(5,j+(-1:1))),c));
                    m = mean(x(:));
                    v = var(x(:),1);
                    z = m;
                    if v > sigma^2, z = m+(1-sigma^2/v)*(x(2,2)-m); end
                    assert(y(i,j,c) == uint8(z));
                end
            end
        end
    end
    disp('Wiener por canal y bordes correctos.');

    carpeta = tempname;
    mkdir(carpeta);
    borrar = onCleanup(@() rmdir(carpeta,'s'));
    original = fullfile(carpeta,'entrada.avi');
    w = VideoWriter(original,'Uncompressed AVI');
    w.FrameRate = 25;
    open(w);
    for k = 1:4, writeVideo(w,patron(k)); end
    close(w);
    [ruta,liberar,op] = vmmPreprocesarISO(original,carpeta,0);
    assert(strcmp(ruta,original) && isempty(liberar) && isempty(op));
    assert(isscalar(dir(fullfile(carpeta,'*.avi'))));
    [ruta,liberar,op] = vmmPreprocesarISO(original,carpeta,6);
    assert(isa(liberar,'onCleanup') && ~strcmp(ruta,original) && op.sigmaRGB8 == 6 && ~op.temporal);
    verificar(ruta,6);
    clear liberar
    assert(~isfile(ruta));
    [ruta,liberar,op] = vmmPreprocesarISO(original,carpeta,'Rabie2004');
    assert(isa(liberar,'onCleanup') && strcmp(op.method,'HM-ACWMF') && ~op.temporal);
    assert(strcmp(op.doi,'10.1117/1.1668279') && isequal(op.varianceLab,[21.4 30.4 71.3]));
    assert(isequal(op.maxWindow,[5 13 13]) && isequal(op.zeta,[1 4 4]) && op.eta == 0.8);
    v = VideoReader(ruta);
    assert(v.FrameRate == 25 && v.Width == 64 && v.Height == 48);
    for k = 1:4
        assert(isequal(readFrame(v),vmmRabieISO(patron(k))));
    end
    assert(~hasFrame(v));
    clear v liberar
    assert(~isfile(ruta));
    [ruta,liberar,op] = vmmPreprocesarISO(original,carpeta,'Jin2025');
    assert(isa(liberar,'onCleanup') && strcmp(op.method,'Jin2025-adapted') && op.temporal);
    assert(strcmp(op.doi,'10.1109/CVPR52734.2025.00200') && op.radius==2 && op.tile==8);
    v = VideoReader(ruta);
    assert(v.FrameRate==25 && v.Width==64 && v.Height==48);
    for k = 1:4
        % Los cambios abruptos del patrón deben aislar los cuatro cuadros.
        assert(isequal(readFrame(v),vmmVideoISO({patron(k)},1,op)));
    end
    assert(~hasFrame(v));
    clear v liberar
    assert(~isfile(ruta));
    try
        [~,liberar] = vmmPreprocesarISO(original,carpeta,3,@(~) error('VM:Test','Interrupción')); %#ok<ASGLU>
        error('Faltó propagar el fallo.');
    catch fallo
        assert(strcmp(fallo.identifier,'VM:Test'));
    end
    assert(isscalar(dir(fullfile(carpeta,'*.avi'))));
    verificar(original,0);
    disp('Bypass, AVI temporal, original y limpieza correctos.');

    f = iniciar_vm('procesar','off');
    cerrar = onCleanup(@() delete(f));
    assert(numel(findall(f,'Tag','DenoiseISO')) == 3);
    for tab = findall(f,'Type','uitab')'
        casilla = findall(tab,'Tag','DenoiseISO');
        nivel = findall(tab,'Tag','NivelDenoiseISO');
        modo = findall(tab,'Tag','ModoMagnificacion');
        assert(~casilla.Value && strcmp(nivel.Enable,'off') && strcmp(nivel.Value,'Jin2025'));
        assert(isequal(nivel.ItemsData,{'Jin2025','Rabie2004',3,6,10}));
        casilla.Value = true;
        casilla.ValueChangedFcn(casilla,[]);
        assert(strcmp(nivel.Enable,'on'));
        nivel.Value = 6;
        modo.Value = 'Color';
        modo.ValueChangedFcn(modo,[]);
        assert(casilla.Value && nivel.Value == 6 && strcmp(casilla.Visible,'on'));
        casilla.Value = false;
        casilla.ValueChangedFcn(casilla,[]);
        assert(strcmp(nivel.Enable,'off'));
    end
    disp('Controles de ruido ISO correctos en EVM, PVM y Riesz.');
    if probarMotores
        clear cerrar
        probarVistaPrevia(carpeta);
    end
end

function probarVistaPrevia(carpeta)
    archivo = fullfile(carpeta,'control.avi');
    w = VideoWriter(archivo,'Uncompressed AVI');
    w.FrameRate = 24;
    open(w);
    for k = 1:12, writeVideo(w,repmat(patron(1+mod(k-1,4)),[2 2 1])); end
    close(w);
    f = gui_magnification('off',carpeta);
    cerrar = onCleanup(@() delete(f));
    f.WindowState = 'normal';
    f.Position(1:2) = [-2000 -2000];
    f.Visible = 'on';
    drawnow
    grupo = findall(f,'Type','uitabgroup');
    for tab = grupo.Children'
        grupo.SelectedTab = tab;
        pulsar(f,'Reducir video');
        d = findall(groot,'Tag','ReducirVideo');
        d.Position(1:2) = [-2000 -2000];
        cambiar(d,'EntradaReduccion',archivo);
        cambiar(d,'FormatoReduccion','.avi');
        pulsar(d,'Guardar y usar');
        assert(~isvalid(d));
        cambiar(tab,'DenoiseISO',true);
        botones = findall(tab,'Type','uibutton');
        boton = botones(startsWith(string({botones.Text}),'Ejecutar '));
        assert(isscalar(boton));
        for modo = {'Movimiento','Color'}
            cambiar(tab,'ModoMagnificacion',modo{1});
            % 12 cuadros a 24 Hz. Incluir el bin de 2 Hz en las tres familias.
            bajo = findall(tab,'Tag','CorteInferior');
            alto = findall(tab,'Tag','CorteSuperior');
            bajo.Value = 0.5;
            alto.Value = 2.5;
            boton.ButtonPushedFcn(boton,[]);
            assert(strcmp(findall(tab,'Text','Guardar resultado').Enable,'on'));
            paneles = findall(tab,'Type','uipanel');
            assert(any(contains(string({paneles.Title}),'Reducción de ruido ISO · Video · Jin (2025) adaptado')));
            fprintf('Vista previa con ruido ISO · %s · %s correcta.\n',tab.Title,modo{1});
        end
    end
end

function pulsar(f,texto)
    b = findall(f,'Type','uibutton','Text',texto);
    b.ButtonPushedFcn(b,[]);
end

function cambiar(f,tag,valor)
    c = findall(f,'Tag',tag);
    c.Value = valor;
    c.ValueChangedFcn(c,[]);
end

function x = patron(k)
    x = repmat(uint8(40*k),[48 64 3]);
    x(20,30,1) = x(20,30,1)+9;
    x(:,33:end,2) = 230;
end

function verificar(ruta,sigma)
    v = VideoReader(ruta);
    assert(v.FrameRate == 25 && v.Width == 64 && v.Height == 48);
    for k = 1:4
        x = readFrame(v);
        assert(isequal(x,vmmDenoiseISO(patron(k),sigma)));
        if sigma > 0
            % Para k=4 el contraste de 70 niveles da 229,23 en el borde.
            assert(x(20,30,1) == 40*k+1 && x(20,33,2) == 230-(k==4));
        end
    end
    assert(~hasFrame(v));
end
