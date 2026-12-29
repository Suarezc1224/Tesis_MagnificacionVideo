function reproductor=vmmReproduccionPar(padre,ejes,play,exclusiva,estado)
% Una sola posición de reproducción para el original y su vista previa.
archivos={}; lectores={}; imagenes={}; reloj=[]; actual=1; n=0; fps=1; nEntrada=0;
linea=vmmBarraReproduccion(padre,@buscar,@pausar);
play.ButtonPushedFcn=@alternar;
reproductor=struct('panel',linea.panel,'cargar',@cargar,'liberar',@liberar, ...
    'quitarSalida',@quitarSalida,'refrescar',@refrescar);

    function tasa=cargar(rutas,cuadros)
        % Validar ambas entradas antes de reemplazar la vista anterior.
        nuevos=cellfun(@(ruta) VideoReader(ruta),rutas,'UniformOutput',false);
        if nargin<2 || numel(cuadros)~=numel(rutas) || any(~isfinite(cuadros) | cuadros<1)
            cuadros=cellfun(@(r) double(r.NumFrames),nuevos);
        end
        inicio=cellfun(@(r) readFrame(r),nuevos,'UniformOutput',false);
        liberar();
        archivos=rutas; lectores=nuevos;
        tasa=lectores{1}.FrameRate;
        fps=min(cellfun(@(r) r.FrameRate,lectores));
        nEntrada=cuadros(1); n=min(cuadros); actual=1;
        imagenes=cell(size(rutas));
        for j=1:numel(rutas)
            ax=ejes{j};
            cla(ax);
            imagenes{j}=image(ax,inicio{j});
            axis(ax,'image'); axis(ax,'off'); ax.Toolbar.Visible='off';
        end
        linea.configurar(n,fps);
    end

    function quitarSalida()
        liberar();
        if numel(archivos)>1
            archivos=archivos(1); imagenes=imagenes(1); n=nEntrada;
            linea.configurar(n,fps);
            refrescar();
        end
    end

    function refrescar()
        linea.mostrar(actual);
    end

    function alternar(~,~)
        if isempty(archivos), return; end
        if ~isempty(reloj) && isvalid(reloj) && strcmp(reloj.Running,'on')
            pausar();
            return
        end
        exclusiva();
        if isempty(reloj) || ~isvalid(reloj)
            reloj=timer('ExecutionMode','fixedRate','BusyMode','drop', ...
                'Period',max(.03,round(1000/fps)/1000),'TimerFcn',@avanzar, ...
                'Name','ReproductorParVM');
        end
        start(reloj);
        estado(true);
    end

    function avanzar(origen,~)
        if ~isvalid(origen) || ~strcmp(origen.Running,'on') || ~isvalid(play), return; end
        buscar(mod(actual,n)+1);
        drawnow limitrate nocallbacks
    end

    function buscar(k)
        if n==0, return; end
        try
            continuo=~isempty(lectores) && k==actual+1;
            if isempty(lectores)
                lectores=cellfun(@(ruta) VideoReader(ruta),archivos,'UniformOutput',false);
            end
            % Leer primero el par completo. Una lectura fallida no mueve un solo panel.
            cuadros=cell(size(lectores));
            for j=1:numel(lectores)
                if continuo
                    cuadros{j}=readFrame(lectores{j});
                else
                    cuadros{j}=read(lectores{j},k);
                end
            end
            for j=1:numel(imagenes), imagenes{j}.CData=cuadros{j}; end
            actual=k;
            refrescar();
        catch err
            pausar(); lectores={}; refrescar();
            uialert(ancestor(play,'figure'),err.message,'Error de reproducción');
        end
    end

    function pausar()
        if ~isempty(reloj) && isvalid(reloj) && strcmp(reloj.Running,'on')
            stop(reloj);
            estado(false);
        end
    end

    function liberar()
        if ~isempty(reloj) && isvalid(reloj)
            stop(reloj); delete(reloj);
        end
        reloj=[]; lectores={};
        if isvalid(play), estado(false); end
    end
end
