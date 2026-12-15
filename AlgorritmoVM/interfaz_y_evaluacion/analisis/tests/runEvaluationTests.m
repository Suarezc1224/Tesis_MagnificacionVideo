function runEvaluationTests()
%RUNEVALUATIONTESTS Numerical and end-to-end checks with analytic ground truth.
    analysisRoot=fileparts(fileparts(mfilename('fullpath'))); addpath(analysisRoot);
    fs=30; t=(0:299)'/fs; signal=0.4*sin(2*pi*2*t+0.2);
    m=vmmSignalMetrics(signal,fs,[0.5 6],2);
    assert(abs(m.frequencyHz-2)<0.03,'Frecuencia incorrecta.');
    assert(abs(m.amplitude-0.4)<1e-8,'Amplitud incorrecta.');
    assert(abs(m.phaseRad-0.2)<1e-8,'Fase incorrecta.');
    % Rectification must not enter the displacement pipeline (it doubles f).
    rectified=vmmSignalMetrics(abs(signal),fs,[0.5 6],4);
    assert(abs(rectified.frequencyHz-4)<0.04);
    [x,y]=meshgrid(1:96,1:64);
    texture=@(dx) 0.4+0.25*tanh((x-48-dx)/3)+0.1*cos((x-dx)/4).*exp(-((y-32)/25).^2);
    [dx,residual,limited]=vmmRegisterTranslation(texture(0),texture(0.35),'X',4,0);
    assert(abs(dx-0.35)<0.05 && residual<0.005 && ~limited,'Registro positivo incorrecto.');
    dx=vmmRegisterTranslation(texture(0),texture(-0.35),'X',4,0);
    assert(abs(dx+0.35)<0.05,'Se perdio el signo del desplazamiento.');
    failed=false;
    try, vmmRegisterTranslation(ones(40),ones(40),'X',4,0);
    catch exception, failed=strcmp(exception.identifier,'VMM:Texture'); end
    assert(failed,'Una ROI plana no debe producir movimiento fiable.');
    folder=tempname; mkdir(folder); cleanup=onCleanup(@()rmdir(folder,'s')); %#ok<NASGU>
    files=vmmCreateEvaluationDemo(folder);
    options=struct('CaptureFs',30,'Mode','X','BandHz',[0.5 6], ...
        'TargetFrequencyHz',2,'TargetGain',5,'MaxShift',6,'ReferenceFile',files.ideal);
    result=vmmAnalyzeVideos(files.input,{files.ideal},options);
    assert(abs(result.summary.Gain-5)<0.3,'Ganancia sintetica incorrecta.');
    assert(result.summary.RMSEReference<1e-10,'La misma referencia debe tener error nulo.');
    assert(isinf(result.summary.SNRReferenceDB),'El error de referencia nulo debe dar SNR infinita.');
    assert(result.summary.FrameRMSE==0,'Comparacion de imagen incorrecta.');
    assert(isnan(result.summary.ProcessingSeconds),'No se deben inventar tiempos.');
    options.ReferenceFile='';
    result=vmmAnalyzeVideos(files.input,{files.ideal},options);
    assert(isnan(result.summary.SSIM) && isnan(result.summary.RMSEReference));
    result=vmmAnalyzeVideos(files.input,{files.input,files.ideal},options);
    assert(height(result.summary)==2 && abs(result.summary.Gain(1)-1)<0.03, ...
        'El lote debe conservar una fila por salida y el control sin amplificacion.');
    fprintf('TESIS3_EVALUATION_TESTS_PASSED\n');
end
