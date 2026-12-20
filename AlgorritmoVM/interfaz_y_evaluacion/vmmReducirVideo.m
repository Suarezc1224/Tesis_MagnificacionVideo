function plan = vmmReducirVideo(entrada, salida, inicio, fin, anchoMaximo, calidad, progreso)
%VMMREDUCIRVIDEO Recorta y redimensiona cuadro a cuadro, sin cambiar los fps.
% progreso(fraccion,mensaje) devuelve true para cancelar la operación.
    if nargin < 7, progreso = []; end
    validateattributes(calidad,{'numeric'},{'scalar','integer','>=',0,'<=',100});
    [carpeta,~,extension] = fileparts(salida);
    if isempty(carpeta), carpeta = pwd; end
    switch lower(extension)
        case '.mp4'
            perfil = 'MPEG-4';
        case '.avi'
            perfil = 'Motion JPEG AVI';
        otherwise
            error('VM:FormatoInvalido','Elija un archivo de salida MP4 o AVI.');
    end
    comprobarDestino(salida);
    lector = VideoReader(entrada);
    plan = vmmPlanReduccion(lector,inicio,fin,anchoMaximo);
    if ~isfolder(carpeta)
        [ok,mensaje] = mkdir(carpeta);
        if ~ok, error('VM:Carpeta','%s',mensaje); end
    end

    % Como en preparar_video_ligero, avanzar en orden incluso en cámara lenta.
    total = plan.omitir + plan.cuadros;
    reloj = tic;
    informar(0,'Preparando el video');
    for k = 1:plan.omitir
        if ~hasFrame(lector), error('VM:SinInicio','El inicio supera el video disponible.'); end
        readFrame(lector);
        if toc(reloj) >= 0.15
            informar(k/total,'Avanzando al inicio del tramo');
            reloj = tic;
        end
    end

    % Publicar únicamente el archivo ya cerrado y legible en la misma carpeta.
    temporal = [tempname(carpeta) lower(extension)];
    limpiar = onCleanup(@() borrarTemporal(temporal));
    escritor = VideoWriter(temporal,perfil);
    escritor.FrameRate = plan.fps;
    escritor.Quality = calidad;
    open(escritor);
    escritos = 0;
    try
        while (plan.hastaFinal || escritos < plan.cuadros) && hasFrame(lector)
            cuadro = readFrame(lector);
            if size(cuadro,1) ~= plan.alto || size(cuadro,2) ~= plan.ancho
                cuadro = imresize(cuadro,[plan.alto plan.ancho]);
            end
            if size(cuadro,3) == 1, cuadro = repmat(cuadro,1,1,3); end
            writeVideo(escritor,cuadro);
            escritos = escritos + 1;
            if toc(reloj) >= 0.15
                informar((plan.omitir + escritos)/total,sprintf('Escritos %d cuadros',escritos));
                reloj = tic;
            end
        end
    catch fallo
        close(escritor);
        rethrow(fallo);
    end
    close(escritor);
    if escritos < 2
        error('VM:TramoCorto','Se leyeron menos de dos cuadros. Elija un tramo más largo.');
    end
    plan.cuadros = escritos;
    informar(1,'Comprobando el video reducido');
    verificarVideo(temporal,plan);
    comprobarDestino(salida);
    [ok,mensaje] = movefile(temporal,salida);
    if ~ok, error('VM:GuardarVideo','%s',mensaje); end

    function informar(fraccion,mensaje)
        if ~isempty(progreso) && progreso(min(1,fraccion),mensaje)
            error('VM:Cancelado','Reducción cancelada.');
        end
    end
end

function comprobarDestino(salida)
    if isfile(salida) || isfolder(salida)
        error('VM:DestinoOcupado','Ya existe el destino. Elija otro nombre para conservar el archivo.');
    end
end

function verificarVideo(archivo,plan)
    video = VideoReader(archivo);
    if ~hasFrame(video) || video.Width ~= plan.ancho || video.Height ~= plan.alto || ...
            abs(video.FrameRate-plan.fps) > max(0.001,plan.fps*1e-4)
        error('VM:VideoReducido','El codificador no conservó el tamaño o los fps. Pruebe el otro formato.');
    end
    readFrame(video);
end

function borrarTemporal(archivo)
    if isfile(archivo), delete(archivo); end
end
