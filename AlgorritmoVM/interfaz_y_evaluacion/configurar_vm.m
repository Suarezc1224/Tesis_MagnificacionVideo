function configurar_vm(familia)
%CONFIGURAR_VM Activa las dependencias locales durante la sesión de MATLAB.
    if nargin<1, familia = 'EVM'; end
    familia = validatestring(familia,{'EVM','PVM','Riesz'});
    aplicacion = fileparts(mfilename('fullpath'));
    raiz = fileparts(aplicacion);
    pvm = fullfile(raiz,'PVM');
    evm = fullfile(raiz,'EVM');
    metodos = fullfile(pvm,'metodos');
    addpath(aplicacion, fullfile(aplicacion,'analisis'), fullfile(raiz,'Riesz'), ...
        fullfile(raiz,'GestionProcesamiento','RGB'), ...
        fullfile(pvm,'pyrToolsExt'), evm, fullfile(evm,'Util'), ...
        pvm, fullfile(pvm,'Filters'), fullfile(pvm,'Util'), ...
        fullfile(metodos,'common'), fullfile(metodos,'bilateral_magnification'), ...
        fullfile(metodos,'jerk_aware_acceleration'), ...
        fullfile(metodos,'handheld_phase_magnification'), '-begin');
    % Sólo una copia pública de matlabPyrTools debe resolver cada llamada.
    for nombre = {'EVM','PVM'}
        biblioteca = fullfile(raiz,nombre{1},'matlabPyrTools');
        if strcmp(nombre{1},familia)
            addpath(biblioteca,'-begin');
        elseif any(strcmpi(strsplit(path,pathsep),biblioteca))
            rmpath(biblioteca);
        end
    end
end
