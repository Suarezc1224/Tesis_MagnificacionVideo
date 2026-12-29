function ventana = iniciar_vm(modo, visibilidad)
%INICIAR_VM Abre la interfaz de procesamiento o el evaluador de videos.
% iniciar_vm             Abre EVM, PVM y Riesz con sus complementos.
% iniciar_vm('evaluar')  Compara movimiento, luminancia o color en una ROI.
% iniciar_vm('comparar') Reproduce el mosaico y compara costos por etapa.
% En las tres pestañas, Modo permite elegir Movimiento o Color.
% Cada pestaña ofrece los filtros temporales de su propia familia.
% El cuadro Complementos muestra las variantes compatibles y sus parámetros.
% Color ofrece crominancia I/Q y luminancia Y en las tres familias.
    if nargin < 1, modo = 'procesar'; end
    if nargin < 2, visibilidad = 'on'; end
    aplicacion = fullfile(fileparts(mfilename('fullpath')), 'interfaz_y_evaluacion');
    addpath(aplicacion, '-begin');
    switch validatestring(modo, {'procesar','evaluar','comparar'})
        case 'procesar'
            ventana = gui_magnification(visibilidad);
        case 'evaluar'
            configurar_vm();
            ventana = gui_evaluacion_videos(visibilidad);
        case 'comparar'
            ventana = gui_comparacion_vm(visibilidad);
    end
end
