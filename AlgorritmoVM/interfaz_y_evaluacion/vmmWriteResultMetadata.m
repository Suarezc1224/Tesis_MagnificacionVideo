function vmmWriteResultMetadata(destination, inputFile, previewFile, parameters, seconds, tag, resources)
%VMMWRITERESULTMETADATA Sidecar kept with a labelled AVI for scientific use.
    if nargin<7, resources=struct; end
    inputReader=VideoReader(inputFile); reader=VideoReader(previewFile);
    metadata=struct('schemaVersion','Tesis3-processing-1.0', ...
        'codeVersion','AlgorritmoVM-1','created',datestr(now,30), ...
        'inputFile',inputFile,'outputFile',destination,'resultTag',tag, ...
        'parameters',parameters,'contentHeight',reader.Height,'contentWidth',reader.Width, ...
        'captureFs',parameters.fs,'playbackFs',reader.FrameRate, ...
        'inputFrames',countFrames(inputReader),'outputFrames',countFrames(reader), ...
        'processingSeconds',seconds,'ramPeakMB',NaN, ...
        'notes','Banda de parametros anadida fuera del contenido. No incluirla en las mediciones.');
    if isfield(parameters,'captureBasis')
        metadata.filterFs=parameters.fs;
        metadata.captureBasis=parameters.captureBasis;
        metadata.effectiveCaptureFs=parameters.effectiveFsHz;
        metadata.captureDurationSeconds=parameters.captureDurationSeconds;
        metadata.captureRatio=parameters.captureRatio;
        metadata.notes=[metadata.notes ' captureFs y filterFs usan el eje del clip. ' ...
            'Para el eje de captura consultar effectiveCaptureFs y captureBasis.'];
    end
    if isfield(resources,'ramMaxMB'), metadata.ramPeakMB=resources.ramMaxMB; end
    if isfield(resources,'cpuAveragePercent'), metadata.cpuAveragePercent=resources.cpuAveragePercent; end
    if isfield(resources,'stageSeconds'), metadata.stageSeconds=resources.stageSeconds; end
    if isfield(resources,'stageResources')
        metadata.stageResources=resources.stageResources;
        metadata.samplingSeconds=resources.samplingSeconds;
        metadata.resourceScope='MATLAB process, resident memory in MiB, CPU in seconds and percent of logical capacity';
    end
    if isfield(resources,'processingRatio')
        fields = {'ramStartMB','ramIncrementalMB','ramSamples','cpuSeconds', ...
            'processorCount','fpsProcessing','processingRatio','operationalClass','id'};
        for k=1:numel(fields)
            metadata.(fields{k}) = resources.(fields{k});
        end
        metadata.ramUnit = 'MiB';
    end
    [folder,name]=fileparts(destination); target=fullfile(folder,[name '.json']);
    fid=fopen(target,'w','n','UTF-8');
    if fid<0, error('VMM:Metadata','No se pudo guardar %s.',target); end
    cleanup=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fprintf(fid,'%s',jsonencode(metadata,'PrettyPrint',true));
end

function count=countFrames(reader)
    count=0;
    while hasFrame(reader), readFrame(reader); count=count+1; end
end
