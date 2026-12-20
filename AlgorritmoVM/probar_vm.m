function probar_vm()
%PROBAR_VM Numerical, video, metadata and export verification.
    root=fileparts(mfilename('fullpath'));
    code=fullfile(root,'interfaz_y_evaluacion');
    addpath(code,fullfile(code,'analisis','tests'),fullfile(root,'PVM','metodos','tests'));
    configurar_vm();
    testFiltrosInterfaz();
    testReducirVideo();
    testGuidedFilter2D();
    testGuidedEvmRiesz();
    testComplementosColor();
    runEvaluationTests();
    runProcessingSmokeTests();
    fs=30; count=300; t=(0:count-1)/fs;
    wave=reshape(sin(2*pi*2*t),1,1,count);
    filtered=ideal_bandpassing(wave,3,1,3,fs);
    assert(max(abs(filtered(:)-wave(:)))<1e-5,'La mascara ideal altera una sinusoide en banda.');
    filtered=FIRWindowBP(wave,1/fs,3/fs);
    assert(max(abs(filtered(:)-wave(:)))<1e-4,'FIR pierde amplitud o fase en el centro de banda.');
    d=1-cos(2*pi*2/fs); rate=sqrt(d*d+2*d)-d;
    response=rate/(1-(1-rate)*exp(-1i*2*pi*2/fs));
    assert(abs(abs(response)-1/sqrt(2))<1e-10,'Conversion IIR incorrecta.');
    constant=single(ones(32,48)*0.4);
    output=vmmRowGdgif(constant,8,1e-4);
    assert(isequal(output,constant),'GDGIF no conserva una imagen constante.');
    for kind={'octave','halfOctave','smoothHalfOctave','quarterOctave'}
        pyramid=vmmCreatePhasePyramid([64 64],kind{1});
        assert(isfield(pyramid,'scalesPerOctave'));
        if strcmp(kind{1},'octave'), expected=1;
        elseif strcmp(kind{1},'quarterOctave'), expected=4;
        else, expected=2; end
        assert(pyramid.scalesPerOctave==expected,'Escalas incorrectas.');
    end
    folder=tempname; mkdir(folder); cleanup=onCleanup(@()rmdir(folder,'s')); %#ok<NASGU>
    testVibrationPlots(folder);
    files=vmmCreateEvaluationDemo(folder);
    phaseFolder=fullfile(folder,'fase'); mkdir(phaseFolder);
    generated=phaseAmplify(files.input,1,1,3,30,phaseFolder, ...
        'pyrType','octave','sigma',1,'gdgifRadius',3,'gdgifMu',1e-4);
    phaseReader=VideoReader(fullfile(phaseFolder,generated));
    count=0;
    while hasFrame(phaseReader), readFrame(phaseReader); count=count+1; end
    assert(count==150 && phaseReader.Width==128 && phaseReader.Height==96, ...
        'La variante Phase-Based + GDGIF altera cuadros o dimensiones.');
    clear phaseReader;
    guidedName=phaseAmplify(files.input,1,1,3,30,phaseFolder, ...
        'pyrType','octave','useFrames',[1 12],'guidedRadius',4,'guidedEpsilon',0.01);
    guidedReader=VideoReader(fullfile(phaseFolder,guidedName));
    assert(contains(guidedName,'GF2D') && size(read(guidedReader),4)==12, ...
        'La ruta PVM con Guided Filter debe conservar los 12 cuadros de prueba.');
    clear guidedReader;
    destination=fullfile(folder,'etiquetado.avi');
    writeLabeledVideo(files.ideal,destination,'PVM | alpha4 | fs30 | filtroFIR | pyrOctave');
    parameters=struct('fs',30,'alpha',4);
    vmmWriteResultMetadata(destination,files.input,files.ideal,parameters,1,'PVM',struct);
    meta=jsondecode(fileread(fullfile(folder,'etiquetado.json')));
    assert(meta.contentHeight==96 && meta.contentWidth==128 && meta.outputFrames==150);
    reader=VideoReader(destination); assert(reader.Height>96);
    image=readFrame(reader);
    reference=VideoReader(files.ideal); referenceImage=readFrame(reference);
    difference=double(image(1:96,:,:))-double(referenceImage);
    assert(sqrt(mean(difference(:).^2))<5,'La etiqueta modifica la imagen util.');
    options=struct('CaptureFs',30,'Mode','X','BandHz',[0.5 6], ...
        'TargetFrequencyHz',2,'TargetGain',5,'MaxShift',6,'ReferenceFile',files.ideal);
    report=vmmAnalyzeVideos(files.input,{destination},options);
    assert(report.summary.ProcessingSeconds==1 && report.summary.FramesCompared==150);
    exported=vmmExportEvaluation(report,folder);
    assert(isfile(fullfile(exported,'resumen.csv')) && ...
        isfile(fullfile(exported,'07_espacio_tiempo.pdf')) && ...
        isfile(fullfile(exported,'configuracion.json')));
    clear reader reference;
    clear cleanup;
    fprintf('ALGORRITMOVM_ALL_TESTS_PASSED\n');
end
