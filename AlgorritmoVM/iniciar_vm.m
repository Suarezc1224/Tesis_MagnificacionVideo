function ventana = iniciar_vm(modo, visibilidad)
%INICIAR_VM Abre la interfaz de procesamiento o el evaluador de videos.
    if nargin < 1, modo = 'procesar'; end
    if nargin < 2, visibilidad = 'on'; end
    aplicacion = fullfile(fileparts(mfilename('fullpath')), 'interfaz_y_evaluacion');
    addpath(aplicacion, '-begin');
    switch validatestring(modo, {'procesar','evaluar'})
        case 'procesar'
            ventana = gui_magnification(visibilidad);
        case 'evaluar'
            configurar_vm();
            ventana = gui_evaluacion_videos(visibilidad);
    end
end
