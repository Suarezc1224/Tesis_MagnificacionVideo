function raiz = configurar_pruebas_vm(familia)
%CONFIGURAR_PRUEBAS_VM Activa el código local y las pruebas externas.
% Desde Reportes/PruebasVM se puede elegir 'EVM', 'PVM' o 'Riesz'.
    if nargin<1, familia='EVM'; end
    pruebas=fileparts(mfilename('fullpath'));
    raiz=fullfile(fileparts(fileparts(pruebas)),'AlgorritmoVM');
    addpath(pruebas,fullfile(pruebas,'Interfaz'),fullfile(pruebas,'PVM'), ...
        fullfile(pruebas,'Riesz'),fullfile(pruebas,'GestionProcesamiento'), ...
        fullfile(pruebas,'Ejemplos'),raiz,fullfile(raiz,'GestionProcesamiento'), ...
        fullfile(raiz,'interfaz_y_evaluacion'),'-begin');
    configurar_vm(familia);
end
