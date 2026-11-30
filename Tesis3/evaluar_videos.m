function app = evaluar_videos()
%EVALUAR_VIDEOS Abrir el programa de evaluacion objetiva y graficas.
    root=fileparts(mfilename('fullpath'));
    addpath(fullfile(root,'Evaluacion','codigo'),'-begin');
    app=gui_evaluacion_videos();
end
