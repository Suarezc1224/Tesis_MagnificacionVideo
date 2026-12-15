function exported = testVibrationPlots(parent)
%TESTVIBRATIONPLOTS Numerical/plot/export checks; no video generation or decoding.
    analysisRoot=fileparts(fileparts(mfilename('fullpath')));
    addpath(analysisRoot,fileparts(analysisRoot));
    if nargin<1, parent=tempname; end
    fs=30;
    for count=[8 9 31 300 301]
        time=(0:count-1)'/fs;
        signals=[sin(2*pi*2*time)+0.03*cos(2*pi*5*time), ...
            3*sin(2*pi*2*time)+1+0.1*time];
        report=minimalReport(signals,fs);
        spectral=report.spectra;
        lengthWindow=spectral.segmentSamples;
        window=0.5-0.5*cos(2*pi*(0:lengthWindow-1)'/lengthWindow);
        nuisance=[ones(count,1),time-mean(time)];
        centered=signals-nuisance*(nuisance\signals);
        [expected,frequency]=pwelch(centered,window,lengthWindow/2,lengthWindow,fs,'onesided');
        assert(max(abs(expected(:)-spectral.psd(:)))<1e-11, ...
            'La PSD debe coincidir con pwelch, incluidas DC y Nyquist.');
        assert(isequal(frequency,spectral.frequency),'Eje de frecuencia incorrecto.');
        starts=1:(lengthWindow/2):(count-lengthWindow+1);
        energy=zeros(1,size(signals,2));
        for first=starts
            block=centered(first+(0:lengthWindow-1),:);
            energy=energy+sum((block.*window).^2,1)/sum(window.^2);
        end
        energy=energy/numel(starts);
        integrated=sum(spectral.psd,1)*spectral.resolutionHz;
        assert(max(abs(integrated-energy))<1e-11,'La PSD pierde normalizacion de potencia.');
        assert(spectral.segmentCount==numel(starts));
    end

    report=fixtureReport(analysisRoot);
    originalSpectrum=report.spectra.psd(:,1);
    magnifiedSpectrum=report.spectra.psd(:,3);
    assert(max(abs(magnifiedSpectrum-25*originalSpectrum))<1e-10, ...
        'Una ganancia 5 debe multiplicar por 25 la PSD, sin normalizarla por video.');
    assert(max(abs(report.summary.Gain-[3;5;4]))<1e-10);
    assert(max(report.summary.FrequencyVariationPercent)<1e-9);
    changed=report;
    changed.metrics{1}.frequencyHz=2;
    changed.summary.FrequencyHz=[2;2.2;1.8];
    changed=vmmPrepareVibrationReport(changed);
    assert(max(abs(changed.summary.FrequencyShiftHz-[0;0.2;-0.2]))<1e-12);
    assert(max(abs(changed.summary.FrequencyVariationPercent-[0;10;10]))<1e-12);
    changed.metrics{1}.frequencyHz=NaN;
    changed=vmmPrepareVibrationReport(changed);
    assert(all(isnan(changed.summary.FrequencyVariationPercent)), ...
        'Sin pico de entrada no se deben inventar diferencias relativas.');

    [figures,descriptions,titles]=vmmPlotEvaluation(report,'off');
    assert(numel(figures)==10 && numel(descriptions)==10 && numel(titles)==10);
    assert(all(isgraphics(figures)));
    axesList=findall(figures(10),'Type','axes');
    limits=vertcat(axesList.CLim);
    assert(all(all(abs(limits-limits(1,:))<1e-10)), ...
        'Los espectrogramas deben compartir escala de color.');
    delete(figures);

    % Zero signal, intensity and a single-segment spectrogram must remain valid.
    empty=report;
    empty.signals=zeros(size(report.signals));
    empty=rmfield(empty,'spectra');
    empty=minimalReport(empty.signals,fs);
    assert(all(empty.spectra.psd(:)==0));
    assert(all(isnan(empty.summary.FrequencyVariationPercent)));
    short=fixtureReport(analysisRoot,8);
    short.options.Mode='Intensity'; short.units='intensidad normalizada';
    short.signals=zeros(size(short.signals));
    short.metrics=cellfun(@(s)vmmSignalMetrics(s,fs,[0.5 6]), ...
        num2cell(short.signals,1),'UniformOutput',false);
    short.summary.FrequencyHz=NaN(3,1);
    short=rmfield(short,'spectra');
    [figures,~,~]=vmmPlotEvaluation(short,'off');
    assert(all(isgraphics(figures)));
    delete(figures);

    % The optional ideal reference remains separate from the optical baseline.
    ideal=report;
    ideal.referenceIndex=5;
    ideal.signals(:,5)=ideal.signals(:,3);
    ideal.metrics{5}=ideal.metrics{3};
    ideal.series{5}=ideal.series{3};
    ideal=rmfield(ideal,'spectra');
    [figures,~,~]=vmmPlotEvaluation(ideal,'off');
    assert(numel(findall(figures(10),'Type','image'))==5);
    delete(figures);

    app=gui_evaluacion_videos('off');
    cleanup=onCleanup(@()close(app));
    selector=findall(app,'Tag','VMMEvaluationCharts');
    assert(isscalar(selector) && strcmp(selector.Enable,'off'));
    clear cleanup;

    exported=vmmExportEvaluation(report,parent);
    assert(numel(dir(fullfile(exported,'*.png')))==10);
    assert(numel(dir(fullfile(exported,'*.pdf')))==10);
    psd=readtable(fullfile(exported,'psd_welch.csv'));
    assert(max(abs(psd{:,2:end}-report.spectra.psd),[],'all')<1e-10);
    amplitudes=readtable(fullfile(exported,'espectros_amplitud.csv'));
    assert(max(abs(amplitudes{:,2}-report.metrics{1}.spectrum))<1e-10);
    summary=readtable(fullfile(exported,'resumen.csv'));
    assert(all(ismember({'FrequencyShiftHz','FrequencyVariationPercent'},summary.Properties.VariableNames)));
    saved=load(fullfile(exported,'evaluacion.mat'),'report');
    assert(isequaln(saved.report.spectra.power,report.spectra.power));
    metadata=jsondecode(fileread(fullfile(exported,'configuracion.json')));
    assert(metadata.spectralAnalysis.segmentSamples==report.spectra.segmentSamples);
    assert(contains(metadata.frequencyBaseline,'sin sensor fisico'));
    fprintf('VMM_VIBRATION_PLOTS_PASSED\nVMM_VIBRATION_TEST_EXPORT=%s\n',exported);
end

function report=minimalReport(signals,fs)
    metrics=cellfun(@(s)vmmSignalMetrics(s,fs,[0.5 6]), ...
        num2cell(signals,1),'UniformOutput',false);
    frequency=cellfun(@(m)m.frequencyHz,metrics(2:end))';
    report=struct('signals',signals,'options',struct('CaptureFs',fs), ...
        'metrics',{metrics},'summary',table(frequency,'VariableNames',{'FrequencyHz'}));
    report=vmmPrepareVibrationReport(report);
end

function report=fixtureReport(analysisRoot,count)
    if nargin<2, count=300; end
    fs=30; time=(0:count-1)'/fs;
    signal=0.2*sin(2*pi*2*time+0.2);
    signals=signal*[1 3 5 4];
    metrics=cellfun(@(s)vmmSignalMetrics(s,fs,[0.5 6],2), ...
        num2cell(signals,1),'UniformOutput',false);
    labels=["EVM (prueba)";"PVM (prueba)";"Riesz (prueba)"];
    frequency=cellfun(@(m)m.frequencyHz,metrics(2:end))';
    amplitude=cellfun(@(m)m.amplitude,metrics(2:end))';
    summary=table(labels,amplitude,[3;5;4],frequency,zeros(3,1), ...
        'VariableNames',{'Video','Amplitude','Gain','FrequencyHz','PhaseDegrees'});
    fields={'RMSEReference','SNRReferenceDB','SSIM','RegistrationRMSE', ...
        'ClippedPercent','THDPercent','ProcessingSeconds','FPSProcessing', ...
        'ProcessingRatio','RAMPeakMB','RAMIncrementMiB','CPUPercent'};
    for k=1:numel(fields), summary.(fields{k})=NaN(3,1); end
    files={mfilename('fullpath'),fullfile(analysisRoot,'vmmPlotEvaluation.m'), ...
        fullfile(analysisRoot,'vmmSignalMetrics.m'),fullfile(analysisRoot,'vmmPrepareVibrationReport.m')};
    files{1}=[files{1} '.m'];
    series=cell(1,4);
    for k=1:4
        series{k}=struct('strip',repmat(linspace(0,1,20)',1,count), ...
            'file',files{k},'frameCount',0,'playbackFs',NaN);
    end
    options=struct('CaptureFs',fs,'Mode','X','TargetGain',5,'BandHz',[0.5 6]);
    report=struct('schemaVersion','prueba','inputFile',files{1}, ...
        'outputFiles',{files(2:end)},'options',options,'summary',summary, ...
        'time',time,'signals',signals,'metrics',{metrics},'series',{series}, ...
        'offsets',zeros(1,4),'referenceIndex',[],'units','px', ...
        'resolutionHz',fs/count,'warnings',{{ ...
        'PRUEBA FUNCIONAL: senales analiticas en memoria; no resultados de videos ni algoritmos.'}});
    report=vmmPrepareVibrationReport(report);
end
