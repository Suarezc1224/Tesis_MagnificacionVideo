function testGuidedEvmRiesz()
% Verificación funcional en video temporal con textura y movimiento conocidos.
    carpeta = tempname;
    mkdir(carpeta);
    limpiar = onCleanup(@() rmdir(carpeta,'s')); %#ok<NASGU>
    entrada = fullfile(carpeta,'entrada.avi');
    writer = VideoWriter(entrada,'Uncompressed AVI');
    writer.FrameRate = 24;
    open(writer);
    [x,y] = meshgrid(1:64);
    for k = 1:12
        u = x + sin(2*pi*(k-1)/12);
        textura = 100 + 32*cos(2*pi*u/12) + 22*sin(2*pi*(u+y)/9);
        writeVideo(writer,uint8(cat(3,textura+12,textura,textura-8)));
    end
    close(writer);
    for metodo = ["Ideal","Butterworth","IIR","Riesz"]
        if metodo == "Riesz", configurar_vm('Riesz'); else, configurar_vm('EVM'); end
        % Ruta original, apagado explícito y variación independiente de cada ajuste.
        opciones = {{},{0,0.01},{3,0.01},{6,0.01},{3,0.2}};
        cuadros = cell(size(opciones));
        for k = 1:numel(opciones)
            args = opciones{k};
            switch metodo
                case "Ideal"
                    salida = amplify_spatial_lpyr_temporal_ideal(entrada,carpeta,8,12,1,4,24,0.2,[],args{:});
                case "Butterworth"
                    salida = amplify_spatial_lpyr_temporal_butter(entrada,carpeta,8,12,1,4,24,0.2,[],args{:});
                case "IIR"
                    salida = amplify_spatial_lpyr_temporal_iir(entrada,carpeta,8,12,0.4,0.05,0.2,[],args{:});
                case "Riesz"
                    salida = fullfile(carpeta,'riesz.avi');
                    if ~isempty(args)
                        args = {'GuidedRadius',args{1},'GuidedEpsilon',args{2}};
                    end
                    rieszMagnifyVideo(entrada,salida,8,1,4,'Overwrite',true,'Verbose',false,args{:});
            end
            reader = VideoReader(salida);
            cuadros{k} = read(reader);
            assert(reader.FrameRate == 24 && isequal(size(cuadros{k}),[64 64 3 12]));
            clear reader
        end
        assert(isequal(cuadros{1},cuadros{2}),'El modo apagado altera la salida base de %s.',metodo);
        assert(~isequal(cuadros{2},cuadros{3}),'El filtro no afecta la salida de %s.',metodo);
        assert(~isequal(cuadros{3},cuadros{4}),'El radio no afecta la salida de %s.',metodo);
        assert(~isequal(cuadros{3},cuadros{5}),'Epsilon no afecta la salida de %s.',metodo);
        fprintf('Guided Filter verificado en %s.\n',metodo);
    end
end
