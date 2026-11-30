root='C:/Users/joels/OneDrive/Escritorio/Tesis_MagnificacionVideo';
addpath(fullfile(root,'Tesis3'));
probar_tesis3;
run(fullfile(root,'tmp','tesis3_gui_smoke.m'));
code=fullfile(root,'Tesis3','Evaluacion','codigo');
addpath(code); addpath(fullfile(code,'analisis'));
target=fullfile(root,'tmp','tesis3_qa');
files=vmmCreateEvaluationDemo(target);
options=struct('CaptureFs',30,'Mode','X','BandHz',[0.5 6], ...
    'TargetFrequencyHz',2,'TargetGain',5,'MaxShift',6,'ReferenceFile',files.ideal);
report=vmmAnalyzeVideos(files.input,{files.ideal},options);
writetable(report.summary,fullfile(target,'verificacion_sintetica.csv'));
[plots,~]=vmmPlotEvaluation(report,'off');
exportgraphics(plots(1),fullfile(target,'ejemplo_senales.png'),'Resolution',140);
exportgraphics(plots(2),fullfile(target,'ejemplo_espectros.png'),'Resolution',140);
delete(plots);
disp(report.summary(:,{'Amplitude','Gain','FrequencyHz','RMSEReference','FrameRMSE'}));
fprintf('FINAL_VALIDATION_COMPLETED\n');
