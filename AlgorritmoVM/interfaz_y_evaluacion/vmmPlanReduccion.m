function plan = vmmPlanReduccion(video, inicio, fin, anchoMaximo)
%VMMPLANREDUCCION Geometría y cuadros completos según el reloj de reproducción.
    fps = video.FrameRate;
    if ~isfinite(fps) || fps <= 0 || ~isfinite(video.Duration) || video.Duration <= 0
        error('VM:VideoInvalido','No se pudo determinar la duración o los fps del video.');
    end
    if ~isfinite(inicio) || ~isfinite(fin) || inicio < 0 || fin <= inicio || fin > video.Duration
        error('VM:TramoInvalido', ...
            'Indique un inicio desde 0 s y un fin posterior de hasta %.9g s.', video.Duration);
    end
    if ~isfinite(anchoMaximo) || anchoMaximo < 2 || anchoMaximo ~= fix(anchoMaximo)
        error('VM:AnchoInvalido','El ancho máximo debe ser un entero de al menos 2 píxeles.');
    end

    % Evitar que el redondeo binario quite un cuadro en un límite exacto.
    primero = inicio * fps;
    ultimo = fin * fps;
    plan.omitir = ceil(primero - 4*eps(primero));
    plan.hastaFinal = fin == video.Duration;
    if plan.hastaFinal
        % El contenedor solo estima la duración. Al exportar se lee hasta EOF.
        plan.cuadros = round(ultimo) - plan.omitir;
    else
        plan.cuadros = floor(ultimo + 4*eps(ultimo)) - plan.omitir;
    end
    if plan.cuadros < 2
        error('VM:TramoCorto','Amplíe el intervalo para incluir al menos dos cuadros completos.');
    end
    plan.fps = fps;
    plan.ancho = 2 * floor(min(anchoMaximo,video.Width)/2);
    plan.alto = 2 * round(video.Height * plan.ancho / video.Width / 2);
    plan.alto = min(2 * floor(video.Height/2), max(2,plan.alto));
end
