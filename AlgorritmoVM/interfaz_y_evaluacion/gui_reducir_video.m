function ventana = gui_reducir_video(entrada, carpeta, usarVideo, pendiente, visibilidad)
%GUI_REDUCIR_VIDEO Prepara una entrada para la pestaña que abrió el diálogo.
    video = [];
    ocupado = false;
    azul = [0.04 0.22 0.38];
    ventana = uifigure('Name','Reducir video','Tag','ReducirVideo', ...
        'Position',[100 100 660 458],'Visible','off','WindowStyle','modal', ...
        'Resize','off','CloseRequestFcn',@cerrar);
    movegui(ventana,'center');
    panel = uigridlayout(ventana,[10 4],'BackgroundColor',[0.95 0.97 0.99]);
    panel.ColumnWidth = {'1x','1x','1x','1x'};
    panel.RowHeight = {32,24,20,32,30,70,20,32,'1x',36};
    panel.Padding = [20 16 20 16];
    panel.RowSpacing = 8;

    origen = uieditfield(panel,'text','Tag','EntradaReduccion', ...
        'Placeholder','Seleccione un video o pegue su ruta', ...
        'ValueChangedFcn',@cargar);
    origen.Layout.Column = [1 3];
    uibutton(panel,'Text','Seleccionar video…','ButtonPushedFcn',@seleccionar);
    detalle = uilabel(panel,'Text','','FontWeight','bold','FontColor',azul);
    detalle.Layout.Column = [1 4];

    for texto = {'Inicio (s)','Fin (s)','Ancho máx. (px)','Calidad (0–100)'}
        uilabel(panel,'Text',texto{1},'FontWeight','bold','FontColor',azul);
    end
    inicio = numero('InicioSegundos');
    fin = numero('FinSegundos');
    ancho = numero('AnchoMaximo');
    calidad = numero('CalidadVideo');
    calidad.Tooltip = 'Bajar la calidad reduce el peso del archivo. Para ahorrar RAM, reduzca el ancho o el tiempo.';
    fin.Tooltip = 'Segundo de reproducción en el que termina el tramo, contado desde el inicio del archivo.';
    uibutton(panel,'Text','Desde 0 s','ButtonPushedFcn',@(~,~) ajustar(inicio));
    uibutton(panel,'Text','Hasta el final','ButtonPushedFcn',@(~,~) ajustar(fin));
    uibutton(panel,'Text','Ancho original','ButtonPushedFcn',@(~,~) ajustar(ancho));
    formato = uidropdown(panel,'Items',{'MP4 · H.264','AVI · MJPEG'}, ...
        'ItemsData',{'.mp4','.avi'},'Tag','FormatoReduccion','ValueChangedFcn',@actualizar);
    resumen = uilabel(panel,'Text','','Tag','ResumenReduccion','FontSize',13, ...
        'HorizontalAlignment','center','WordWrap','on','BackgroundColor',[0.87 0.94 0.97]);
    resumen.Layout.Column = [1 4];
    etiqueta = uilabel(panel,'Text','Archivo de salida','FontWeight','bold','FontColor',azul);
    etiqueta.Layout.Column = [1 4];
    destino = uieditfield(panel,'text','Editable','off','HorizontalAlignment','right', ...
        'Tag','SalidaReduccion');
    destino.Layout.Column = [1 3];
    uibutton(panel,'Text','Cambiar carpeta…','ButtonPushedFcn',@elegirCarpeta);
    nota = uilabel(panel,'WordWrap','on','FontColor',[0.25 0.34 0.43], ...
        'Text',['Los segundos son de reproducción. Se mantienen los fps y los cuadros consecutivos. ' ...
        'La salida se comprime con pérdida y sin audio. Verifique F_s si grabó a cámara lenta.']);
    nota.Layout.Column = [1 4];
    uibutton(panel,'Text','Cancelar','ButtonPushedFcn',@cerrar);
    uibutton(panel,'Text','Restablecer valores','ButtonPushedFcn',@restablecer, ...
        'Tooltip','Recupera los valores predeterminados sin cambiar el video ni la carpeta.');
    guardar = uibutton(panel,'Text','Solo guardar','ButtonPushedFcn',@(~,~) exportar(false));
    guardar.Layout.Column = 3;
    aplicar = uibutton(panel,'Text','Guardar y usar','FontWeight','bold', ...
        'BackgroundColor',[0.05 0.39 0.62],'FontColor','white', ...
        'ButtonPushedFcn',@(~,~) exportar(true));
    aplicar.Layout.Column = 4;
    origen.Value = entrada;
    cargar();
    ventana.Visible = visibilidad;

    function campo = numero(tag)
        campo = uieditfield(panel,'numeric','Tag',tag,'ValueChangedFcn',@actualizar);
    end

    function restablecer(~,~)
        % Mismos límites que preparar_video_ligero para las grabaciones de Audio.
        inicio.Value = 0;
        fin.Value = 15;
        ancho.Value = 480;
        calidad.Value = 95;
        formato.Value = '.mp4';
        if ~isempty(video)
            fin.Value = min(fin.Value,video.Duration);
            ancho.Value = min(ancho.Value,video.Width);
        end
        actualizar();
    end

    function ajustar(campo)
        if isempty(video), return; end
        if campo == inicio, inicio.Value = 0; end
        if campo == fin, fin.Value = video.Duration; end
        if campo == ancho, ancho.Value = video.Width; end
        actualizar();
    end

    function seleccionar(~,~)
        [nombre,ruta] = uigetfile({'*.mp4;*.avi;*.mov;*.m4v;*.wmv','Videos'}, ...
            'Seleccionar el video que desea reducir');
        if isequal(nombre,0), return; end
        origen.Value = fullfile(ruta,nombre);
        cargar();
    end

    function cargar(~,~)
        video = [];
        detalle.Text = '';
        detalle.Tooltip = '';
        origen.Value = strip(strtrim(origen.Value),'both','"');
        origen.Tooltip = origen.Value;
        if ~isempty(origen.Value)
            try
                lector = VideoReader(origen.Value);
                video = struct('Width',lector.Width,'Height',lector.Height, ...
                    'FrameRate',lector.FrameRate,'Duration',lector.Duration);
                detalle.Text = sprintf('%s    ·    %d × %d px    ·    %.6g fps    ·    %.8g s', ...
                    nombreVisible(origen.Value),video.Width,video.Height,video.FrameRate,video.Duration);
            catch fallo
                video = [];
                detalle.Text = 'No se pudo abrir el video. Revise la ruta y el formato.';
                detalle.Tooltip = fallo.message;
            end
        end
        restablecer();
    end

    function elegirCarpeta(~,~)
        base = carpeta;
        if ~isfolder(base), base = pwd; end
        seleccion = uigetdir(base,'Guardar videos reducidos en');
        if isequal(seleccion,0), return; end
        carpeta = seleccion;
        actualizar();
    end

    function actualizar(~,~)
        guardar.Enable = 'off';
        aplicar.Enable = 'off';
        resumen.FontColor = azul;
        if isempty(video)
            resumen.Text = 'Seleccione el video para ver la duración y el tamaño del tramo.';
            etiqueta.Text = 'Archivo de salida';
            destino.Value = '';
            destino.Tooltip = '';
            return
        end
        [~,nombre] = fileparts(origen.Value);
        base = fullfile(carpeta,[nombre '_reducido']);
        archivo = [base formato.Value];
        n = 1;
        while isfile(archivo) || isfolder(archivo)
            archivo = sprintf('%s_%d%s',base,n,formato.Value);
            n = n+1;
        end
        etiqueta.Text = ['Archivo de salida    ·    ' nombreVisible(archivo)];
        destino.Value = archivo;
        destino.Tooltip = archivo;
        try
            p = vmmPlanReduccion(video,inicio.Value,fin.Value,ancho.Value);
            if ~ismember(calidad.Value,0:100)
                error('VM:CalidadInvalida','La calidad debe ser un entero entre 0 y 100.');
            end
        catch fallo
            resumen.FontColor = [0.70 0.16 0.09];
            resumen.Text = fallo.message;
            return
        end
        original = video.Width * video.Height * round(video.Duration*p.fps) * 3 / 2^20;
        reducido = p.ancho * p.alto * p.cuadros * 3 / 2^20;
        resumen.Text = sprintf(['Salida    %d × %d px    ·    %.5g s    ·    %d cuadros a %.6g fps\n' ...
            'RGB sin comprimir (8 bits/canal)    %.2f → %.2f MiB    ·    %.1f %% menos\n' ...
            'Estimación para los cuadros. La magnificación requiere RAM adicional.'], ...
            p.ancho,p.alto,p.cuadros/p.fps,p.cuadros,p.fps,original,reducido,100*(1-reducido/original));
        guardar.Enable = 'on';
        aplicar.Enable = 'on';
    end

    function exportar(usar)
        if ocupado, return; end
        if usar && pendiente
            opcion = uiconfirm(ventana,'Al cargar el nuevo clip se descartará la vista previa sin guardar.', ...
                'Cambiar la entrada','Options',{'Continuar','Cancelar'}, ...
                'DefaultOption','Cancelar','CancelOption','Cancelar');
            if ~strcmp(opcion,'Continuar'), return; end
        end
        archivo = destino.Value;
        barra = uiprogressdlg(ventana,'Title','Reducir video','Message','Preparando…', ...
            'Cancelable','on','CancelText','Cancelar');
        ocupado = true;
        try
            p = vmmReducirVideo(origen.Value,archivo,inicio.Value,fin.Value,ancho.Value, ...
                calidad.Value,@progreso);
        catch fallo
            ocupado = false;
            close(barra);
            actualizar();
            if ~strcmp(fallo.identifier,'VM:Cancelado')
                uialert(ventana,fallo.message,'No se pudo reducir el video');
            end
            return
        end
        ocupado = false;
        close(barra);
        if usar
            fuente = origen.Value;
            delete(ventana);
            usarVideo(fuente,archivo);
        else
            actualizar();
            uialert(ventana,sprintf('%d × %d px, %d cuadros, %.5g s\n%s', ...
                p.ancho,p.alto,p.cuadros,p.cuadros/p.fps,archivo),'Video guardado','Icon','success');
        end

        function cancelar = progreso(fraccion,mensaje)
            barra.Value = fraccion;
            barra.Message = sprintf('%d %%   %s',round(fraccion*100),mensaje);
            drawnow;
            cancelar = barra.CancelRequested;
        end
    end

    function cerrar(~,~)
        if ~ocupado, delete(ventana); end
    end
end

function nombre = nombreVisible(ruta)
    [~,base,extension] = fileparts(ruta);
    if numel(base) > 32
        base = [base(1:14) '…' base(end-16:end)];
    end
    nombre = [base extension];
end
