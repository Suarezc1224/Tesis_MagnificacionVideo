root='C:/Users/joels/OneDrive/Escritorio/Tesis_MagnificacionVideo';
code=fullfile(root,'Tesis3','Evaluacion','codigo');
addpath(code); addpath(genpath(fullfile(code,'analisis')));
runEvaluationTests;
folder=fullfile(root,'tmp','tesis3_qa');
files=vmmCreateEvaluationDemo(folder);
options=struct('CaptureFs',30,'Mode','X','BandHz',[0.5 6], ...
    'TargetFrequencyHz',2,'TargetGain',5,'MaxShift',6,'ReferenceFile',files.ideal);
report=vmmAnalyzeVideos(files.input,{files.ideal},options);
exported=vmmExportEvaluation(report,folder);
for item={'01_senales.png','02_espectros.png','03_ganancia_fase.png','04_referencia.png'}
    copyfile(fullfile(exported,item{1}),fullfile(folder,item{1}));
end
writetable(report.summary,fullfile(folder,'verificacion_sintetica.csv'));
disp(report.summary(:,{'Amplitude','Gain','FrequencyHz','RMSEReference','SNRReferenceDB'}));
fprintf('FINAL_EXPORT_VERIFIED\n');
