function ventana = iniciar_vm(modo, visibilidad)
%INICIAR_VM Abre la interfaz de procesamiento o el evaluador de videos.
% iniciar_vm             Abre EVM, PVM y Riesz con sus complementos.
% iniciar_vm('evaluar')  Compara movimiento, luminancia o color en una ROI.
% En las tres pestañas, Modo permite elegir Movimiento o Color.
% Color ofrece crominancia I/Q y luminancia Y en las tres familias.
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
