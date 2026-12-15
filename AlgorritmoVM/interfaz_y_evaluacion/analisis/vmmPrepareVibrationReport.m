function report = vmmPrepareVibrationReport(report)
%VMMPREPAREVIBRATIONREPORT Optical frequency comparison and Welch spectra.
% Uses only the already measured, common-window signals. No video is reopened.
    originalFrequency=report.metrics{1}.frequencyHz;
    outputFrequency=report.summary.FrequencyHz;
    report.summary.OriginalFrequencyHz=repmat(originalFrequency,height(report.summary),1);
    report.summary.FrequencyShiftHz=outputFrequency-originalFrequency;
    variation=NaN(size(outputFrequency));
    if isfinite(originalFrequency) && originalFrequency>0
        variation=100*abs(outputFrequency-originalFrequency)/originalFrequency;
    end
    report.summary.FrequencyVariationPercent=variation;
    report.frequencyBaseline='Video original; referencia optica, sin sensor fisico';
    if ~isfield(report,'spectra')
        report.spectra=welchSpectra(report.signals,report.options.CaptureFs);
    end
    report.schemaVersion='AlgorritmoVM-evaluation-1.1';
end

function spectra=welchSpectra(signals,fs)
    validateattributes(signals,{'numeric'},{'2d','real','finite','nonempty'});
    validateattributes(fs,{'numeric'},{'scalar','positive','finite'});
    signals=double(signals);
    count=size(signals,1);
    if count<8, error('VMM:ShortSignal','Se necesitan al menos 8 muestras.'); end
    segmentLength=max(8,2^floor(log2(count/4)));
    overlap=segmentLength/2;
    starts=1:(segmentLength-overlap):(count-segmentLength+1);
    time=(0:count-1)'/fs;
    nuisance=[ones(count,1),time-mean(time)];
    centered=signals-nuisance*(nuisance\signals);
    window=0.5-0.5*cos(2*pi*(0:segmentLength-1)'/segmentLength);
    bins=(0:segmentLength/2)';
    power=zeros(numel(bins),numel(starts),size(signals,2));
    for k=1:numel(starts)
        indices=starts(k)+(0:segmentLength-1);
        transformed=fft(centered(indices,:).*window,segmentLength,1);
        density=abs(transformed(bins+1,:)).^2/(fs*sum(window.^2));
        density(2:end-1,:)=2*density(2:end-1,:);
        power(:,k,:)=reshape(density,numel(bins),1,size(signals,2));
    end
    spectra=struct('frequency',bins*fs/segmentLength, ...
        'timeCenters',((starts-1)+(segmentLength-1)/2)'/fs, ...
        'psd',reshape(mean(power,2),numel(bins),size(signals,2)), ...
        'power',power,'window','Hann periodica', ...
        'segmentSamples',segmentLength,'overlapSamples',overlap, ...
        'fftSamples',segmentLength,'segmentCount',numel(starts), ...
        'resolutionHz',fs/segmentLength,'detrend','Media y tendencia lineal global');
end
