function report = vmmAnalyzeVideos(inputFile, outputFiles, options)
%VMMANALYZEVIDEOS Classical, reproducible evaluation of magnified videos.
% Options: CaptureFs, ROI [x y width height], Mode ('X','Y','Intensity',
% 'Red','Green','Blue','GreenMinusRed'),
% BandHz, TargetFrequencyHz, TargetGain, MaxShift, StartSeconds, EndSeconds,
% PixelScale (physical units/pixel), ReferenceFile (IDEAL output, optional),
% FrameOffsets (first output frame's zero-based index in the original), ProgressFcn.
    if nargin<3, options=struct; end
    defaults=struct('CaptureFs',30,'ROI',[],'Mode','X','BandHz',[0.5 5], ...
        'TargetFrequencyHz',NaN,'TargetGain',NaN,'MaxShift',8, ...
        'StartSeconds',0,'EndSeconds',Inf,'PixelScale',1,'ReferenceFile','', ...
        'FrameOffsets',[],'ProgressFcn',[]);
    names=fieldnames(defaults);
    for k=1:numel(names)
        if ~isfield(options,names{k}), options.(names{k})=defaults.(names{k}); end
    end
    outputFiles=cellstr(string(outputFiles(:)));
    if isempty(outputFiles), error('VMM:Outputs','Seleccione al menos una salida.'); end
    validateattributes(options.CaptureFs,{'numeric'},{'scalar','finite','positive'});
    validateattributes(options.PixelScale,{'numeric'},{'scalar','finite','positive'});
    colorModes={'Red','Green','Blue','GreenMinusRed'};
    options.Mode=validatestring(options.Mode,[{'X','Y','Intensity'},colorModes]);
    if ~ismember(options.Mode,{'X','Y'}), options.PixelScale=1; end
    validateattributes(options.StartSeconds,{'numeric'},{'scalar','finite','nonnegative'});
    if ~(isscalar(options.EndSeconds) && options.EndSeconds>options.StartSeconds)
        error('VMM:Window','El final debe ser posterior al inicio.');
    end
    if ~(isnan(options.TargetFrequencyHz) || ...
            (options.TargetFrequencyHz>0 && options.TargetFrequencyHz<options.CaptureFs/2))
        error('VMM:Frequency','f0 debe estar entre cero y Nyquist, o ser NaN.');
    end
    if ~isnan(options.TargetGain) && ~(isfinite(options.TargetGain) && options.TargetGain>0)
        error('VMM:Gain','La ganancia objetivo debe ser positiva o NaN.');
    end
    reader=VideoReader(inputFile);
    first=readFrame(reader); first=gray(first);
    imageSize=size(first);
    if isempty(options.ROI), options.ROI=[1 1 imageSize(2) imageSize(1)]; end
    roi=round(options.ROI);
    validateattributes(roi,{'numeric'},{'vector','numel',4,'finite','positive'});
    if roi(1)+roi(3)-1>imageSize(2) || roi(2)+roi(4)-1>imageSize(1)
        error('VMM:ROI','La ROI debe estar dentro del video original.');
    end
    options.ROI=roi;
    rows=roi(2):roi(2)+roi(4)-1; columns=roi(1):roi(1)+roi(3)-1;
    template=first(rows,columns);
    allFiles=[{char(inputFile)},outputFiles'];
    allFiles=allFiles(:)';
    if isempty(options.FrameOffsets), options.FrameOffsets=zeros(1,numel(outputFiles)); end
    validateattributes(options.FrameOffsets,{'numeric'}, ...
        {'vector','numel',numel(outputFiles),'integer','nonnegative','finite'});
    offsets=[0 options.FrameOffsets(:)'];
    referenceIndex=[];
    if ~isempty(options.ReferenceFile)
        allFiles{end+1}=char(options.ReferenceFile);
        offsets(end+1)=0;
        referenceIndex=numel(allFiles);
    end
    series=cell(1,numel(allFiles)); warnings={};
    started=tic;
    for k=1:numel(allFiles)
        if ~isempty(options.ProgressFcn)
            options.ProgressFcn((k-1)/numel(allFiles),sprintf('Midiendo video %d de %d',k,numel(allFiles)));
        end
        % Paired frame metrics compare to the ideal at the original frame index.
        reference='';
        if ~isempty(referenceIndex) && k>1 && k~=referenceIndex
            reference=options.ReferenceFile;
        end
        series{k}=readSeries(allFiles{k},template,roi,imageSize,options,reference,offsets(k));
        data=series{k}.metadata;
        if isfield(data,'captureFs') && isnumeric(data.captureFs) && isscalar(data.captureFs) && ...
                abs(data.captureFs-options.CaptureFs)>1e-6
            warnings{end+1}=sprintf('fs declarada no coincide con el JSON de %s.',allFiles{k}); %#ok<AGROW>
        end
    end
    firstIndex=max([offsets,ceil(options.StartSeconds*options.CaptureFs)]);
    lastIndex=min(cellfun(@(s)s.frameCount,series)+offsets-1);
    if isfinite(options.EndSeconds)
        lastIndex=min(lastIndex,ceil(options.EndSeconds*options.CaptureFs)-1);
    end
    originalIndices=(firstIndex:lastIndex)';
    if numel(originalIndices)<8
        error('VMM:ShortWindow','El intervalo comun tiene menos de 8 cuadros.');
    end
    counts=cellfun(@(s)s.frameCount,series);
    if any(counts~=counts(1)) || any(offsets~=0)
        warnings{end+1}='Cuadros o desplazamientos temporales distintos: se usa la interseccion declarada, sin alinear por correlacion.';
    end
    metrics=cell(size(series));
    signals=zeros(numel(originalIndices),numel(series));
    for k=1:numel(series)
        indices=originalIndices-offsets(k)+1;
        signals(:,k)=series{k}.signal(indices)*options.PixelScale;
    end
    metrics{1}=vmmSignalMetrics(signals(:,1),options.CaptureFs,options.BandHz,options.TargetFrequencyHz);
    f0=metrics{1}.fitFrequencyHz;
    if ~isfinite(f0)
        warnings{end+1}='No se resolvio una frecuencia de entrada fiable; amplitud, ganancia y desfase quedan sin estimar.';
    elseif numel(originalIndices)/options.CaptureFs*f0<3
        warnings{end+1}='La ventana contiene menos de tres ciclos: interprete amplitud y frecuencia con cautela.';
    end
    for k=2:numel(series)
        metrics{k}=vmmSignalMetrics(signals(:,k),options.CaptureFs,options.BandHz,f0);
        if ~isfinite(f0)
            metrics{k}.amplitude=NaN; metrics{k}.phaseRad=NaN;
            metrics{k}.snrFitDB=NaN; metrics{k}.thdPercent=NaN;
        end
    end
    rowsSummary=struct([]);
    for j=1:numel(outputFiles)
        k=j+1; m=metrics{k}; indices=originalIndices-offsets(k)+1;
        gain=NaN; phase=NaN;
        if metrics{1}.amplitude>1e-8
            gain=m.amplitude/metrics{1}.amplitude;
            phase=atan2(sin(m.phaseRad-metrics{1}.phaseRad), ...
                cos(m.phaseRad-metrics{1}.phaseRad))*180/pi;
        end
        rmse=NaN; snr=NaN; errorAmplitude=NaN; errorFrequency=NaN;
        frameRMSE=NaN; ssimMean=NaN;
        if ~isempty(referenceIndex)
            referenceSignal=signals(:,referenceIndex);
            errorSignal=signals(:,k)-referenceSignal;
            rmse=sqrt(mean(errorSignal.^2));
            referencePower=mean((referenceSignal-mean(referenceSignal)).^2);
            if referencePower>1e-16
                errorPower=mean(errorSignal.^2);
                if errorPower==0, snr=Inf;
                else, snr=10*log10(referencePower/errorPower); end
            end
            ref=metrics{referenceIndex};
            if ref.amplitude>1e-8
                errorAmplitude=100*abs(m.amplitude-ref.amplitude)/ref.amplitude;
            end
            errorFrequency=abs(m.frequencyHz-ref.frequencyHz);
            frameRMSE=mean(series{k}.frameRMSE(indices),'omitnan');
            ssimMean=mean(series{k}.ssim(indices),'omitnan');
        end
        [~,label]=fileparts(outputFiles{j});
        perf=series{k}.metadata;
        seconds=getNumber(perf,'processingSeconds');
        framesProcessed=getNumber(perf,'outputFrames');
        captureFrames=getNumber(perf,'inputFrames');
        fps=NaN; ratio=NaN;
        if seconds>0 && framesProcessed>0, fps=framesProcessed/seconds; end
        captureRate=getNumber(perf,'captureFs');
        if ~isfinite(captureRate) || captureRate<=0, captureRate=options.CaptureFs; end
        if captureFrames>0 && captureRate>0, ratio=seconds/(captureFrames/captureRate); end
        row=struct('Video',string(label),'Amplitude',m.amplitude, ...
            'Gain',gain,'TargetGain',options.TargetGain, ...
            'FrequencyHz',m.frequencyHz,'PhaseDegrees',phase, ...
            'RMSEReference',rmse,'SNRReferenceDB',snr, ...
            'AmplitudeErrorPercent',errorAmplitude,'FrequencyErrorHz',errorFrequency, ...
            'FrameRMSE',frameRMSE,'SSIM',ssimMean,'SNRFitDB',m.snrFitDB, ...
            'THDPercent',m.thdPercent,'ClippedPercent',100*mean(series{k}.clipped(indices)), ...
            'RegistrationRMSE',mean(series{k}.residual(indices),'omitnan'), ...
            'AtLimitPercent',100*mean(series{k}.atLimit(indices)), ...
            'FramesCompared',numel(indices),'ProcessingSeconds',seconds, ...
            'FPSProcessing',fps,'RAMPeakMB',getNumber(perf,'ramPeakMB'), ...
            'RAMIncrementMiB',getNumber(perf,'ramIncrementalMB'), ...
            'CPUPercent',getNumber(perf,'cpuAveragePercent'),'ProcessingRatio',ratio);
        if j==1, rowsSummary=row; else, rowsSummary(end+1)=row; end %#ok<AGROW>
        if any(series{k}.atLimit(indices))
            warnings{end+1}=sprintf('%s: el registro alcanzo el limite de busqueda.',label); %#ok<AGROW>
        end
    end
    if isempty(referenceIndex)
        warnings{end+1}='Sin referencia ideal: RMSE/SNR de referencia, SSIM y errores frente a la referencia quedan como NaN.';
    end
    summary=struct2table(rowsSummary);
    if any(~isfinite(summary.ProcessingSeconds))
        warnings{end+1}='Sin JSON de procesamiento para algunas salidas: no se inventan tiempos ni recursos.';
    end
    if ismember(options.Mode,colorModes)
        channelNames={'R','G','B','G − R'};
        units=[channelNames{strcmp(options.Mode,colorModes)} ' (RGB normalizado)'];
    elseif strcmp(options.Mode,'Intensity'), units='intensidad normalizada';
    elseif options.PixelScale==1, units='px'; else, units='unidad calibrada'; end
    options.ProgressFcn=[];
    report=struct('schemaVersion','Tesis3-evaluation-1.0','inputFile',char(inputFile), ...
        'outputFiles',{outputFiles},'options',options,'summary',summary, ...
        'time',originalIndices/options.CaptureFs,'signals',signals,'metrics',{metrics}, ...
        'series',{series},'offsets',offsets,'referenceIndex',referenceIndex, ...
        'units',units,'resolutionHz',options.CaptureFs/numel(originalIndices), ...
        'warnings',{warnings},'evaluationSeconds',toc(started));
    report=vmmPrepareVibrationReport(report);
    report.evaluationSeconds=toc(started);
end

function s=readSeries(file,template,roi,imageSize,options,referenceFile,frameOffset)
    reader=VideoReader(file); metadata=struct;
    [folder,stem]=fileparts(file); metadataPath=fullfile(folder,[stem '.json']);
    if isfile(metadataPath), metadata=jsondecode(fileread(metadataPath)); end
    contentSize=[reader.Height reader.Width];
    if isfield(metadata,'contentHeight') && isfield(metadata,'contentWidth')
        contentSize=[metadata.contentHeight metadata.contentWidth];
    end
    if ~isequal(contentSize,imageSize) || reader.Height<contentSize(1) || reader.Width<contentSize(2)
        error('VMM:ContentSize', ...
            'Resolucion util incompatible en %s. Conserve el JSON de los videos etiquetados.',file);
    end
    referenceReader=[];
    if ~isempty(referenceFile)
        referenceReader=VideoReader(referenceFile);
        for n=1:frameOffset
            if hasFrame(referenceReader), readFrame(referenceReader); end
        end
    end
    values=[]; residuals=[]; limits=[]; clipped=[]; frameErrors=[]; similarities=[];
    strips=[]; firstFrame=[]; previous=0; count=0;
    motion=ismember(options.Mode,{'X','Y'});
    color=~motion && ~strcmp(options.Mode,'Intensity');
    rows=roi(2):roi(2)+roi(4)-1; columns=roi(1):roi(1)+roi(3)-1;
    while hasFrame(reader)
        rgb=readFrame(reader);
        rgb=rgb(1:imageSize(1),1:imageSize(2),:);
        frame=gray(rgb);
        if isempty(firstFrame), firstFrame=frame; end
        count=count+1;
        if color
            if size(rgb,3)~=3
                error('VMM:Color','El modo de color requiere video RGB en %s.',file);
            end
            patch=colorPatch(im2double(rgb(rows,columns,:)),options.Mode);
        else
            patch=frame(rows,columns);
        end
        if ~motion
            measurement=mean(patch(:)); residual=NaN; atLimit=false;
        else
            [measurement,residual,atLimit]=vmmRegisterTranslation( ...
                template,patch,options.Mode,options.MaxShift,previous);
            previous=measurement;
        end
        values(count,1)=measurement; residuals(count,1)=residual; %#ok<AGROW>
        limits(count,1)=atLimit; %#ok<AGROW>
        clipped(count,1)=mean(frame(:)<=1/255 | frame(:)>=254/255); %#ok<AGROW>
        if strcmp(options.Mode,'Y'), profile=mean(patch,2);
        else, profile=mean(patch,1)'; end
        strips(:,count)=single(profile); %#ok<AGROW>
        frameErrors(count,1)=NaN; similarities(count,1)=NaN; %#ok<AGROW>
        if ~isempty(referenceReader) && hasFrame(referenceReader)
            ideal=gray(readFrame(referenceReader));
            if size(ideal,1)>=imageSize(1) && size(ideal,2)==imageSize(2)
                ideal=ideal(1:imageSize(1),:);
                difference=frame-ideal;
                frameErrors(count,1)=sqrt(mean(difference(:).^2));
                if exist('ssim','file')==2
                    similarities(count,1)=ssim(frame,ideal,'DynamicRange',1);
                end
            end
        end
        if ~isempty(options.ProgressFcn) && mod(count,25)==0
            options.ProgressFcn(0,sprintf('Midiendo %s: cuadro %d',stem,count));
        end
    end
    s=struct('file',file,'signal',values,'residual',residuals,'atLimit',limits, ...
        'clipped',clipped,'frameRMSE',frameErrors,'ssim',similarities, ...
        'strip',strips,'firstFrame',firstFrame,'frameCount',count, ...
        'playbackFs',reader.FrameRate,'metadata',metadata);
end

function patch=colorPatch(rgb,mode)
    switch mode
        case 'Red'
            patch=rgb(:,:,1);
        case 'Green'
            patch=rgb(:,:,2);
        case 'Blue'
            patch=rgb(:,:,3);
        case 'GreenMinusRed'
            patch=rgb(:,:,2)-rgb(:,:,1);
    end
end

function image=gray(frame)
    if isinteger(frame), image=double(frame)/double(intmax(class(frame)));
    else, image=double(frame); end
    if size(image,3)==3
        image=0.299*image(:,:,1)+0.587*image(:,:,2)+0.114*image(:,:,3);
    end
end

function value=getNumber(data,name)
    value=NaN;
    if isfield(data,name) && isnumeric(data.(name)) && isscalar(data.(name))
        value=double(data.(name));
    end
end
