function iniciar_tesis3(version)
%INICIAR_TESIS3 Abrir la interfaz de Filtros o Evaluacion.
% Desde esta carpeta: iniciar_tesis3, iniciar_tesis3('Filtros') o
% iniciar_tesis3('Evaluacion'). Las rutas se resuelven desde este archivo.
    narginchk(0, 1);
    if nargin == 0
        selection = menu('Tesis3 - Seleccione una version', ...
            'Procesar: Filtros', 'Procesar: Evaluacion y registro', 'Evaluar videos y graficas');
        if selection == 0, return; end
        versions = {'Filtros', 'Evaluacion', 'Analisis'};
        version = versions{selection};
    end
    version = validatestring(version, {'Filtros', 'Evaluacion', 'Analisis'}, ...
        mfilename, 'version');
    root = fileparts(mfilename('fullpath'));
    if strcmp(version, 'Analisis')
        addpath(root); evaluar_videos(); return;
    end
    codeRoot = fullfile(root, version, 'codigo');
    if ~isfile(fullfile(codeRoot, 'gui_magnification.m'))
        error('Tesis3:MissingGUI', ...
            'No se encontro la interfaz en %s.', codeRoot);
    end
    addpath(codeRoot, '-begin');
    rehash;
    fprintf('Tesis3: abriendo %s.\n', version);
    fprintf('Resultados: %s\n', fullfile(root, version, 'resultados'));
    gui_magnification();
end
