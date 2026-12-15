function metrics = vmmSignalMetrics(signal, fs, band, fitFrequency)
%VMMSIGNALMETRICS Signed-signal spectrum and sinusoidal least-squares fit.
% Amplitudes have the signal units. SNRFitDB describes a sinusoidal model,
% not a ground-truth sensor SNR. No spectral peak is accepted without contrast.
    validateattributes(signal, {'numeric'}, {'vector','finite','nonempty'});
    validateattributes(fs, {'numeric'}, {'scalar','finite','positive'});
    signal = double(signal(:));
    count = numel(signal);
    if count < 8, error('VMM:ShortSignal', 'Se necesitan al menos 8 muestras.'); end
    if nargin < 3 || isempty(band), band = [fs/count fs/2]; end
    validateattributes(band, {'numeric'}, {'vector','numel',2,'finite','nonnegative'});
    if band(2) <= band(1) || band(2) > fs/2
        error('VMM:Band', 'La banda debe cumplir 0 <= f1 < f2 <= fs/2.');
    end
    time = (0:count-1)'/fs;
    nuisance = [ones(count,1), time-mean(time)];
    centered = signal-nuisance*(nuisance\signal);
    window = 0.5-0.5*cos(2*pi*(0:count-1)'/(count-1));
    spectrum = abs(fft(centered.*window))/sum(window);
    bins = (0:floor(count/2))';
    spectrum = spectrum(bins+1);
    if rem(count,2)==0, spectrum(2:end-1)=2*spectrum(2:end-1);
    else, spectrum(2:end)=2*spectrum(2:end); end
    frequency = bins*fs/count;
    candidates = find(frequency>=band(1) & frequency<=band(2) & bins>0);
    peakHz = NaN; contrast = NaN;
    if ~isempty(candidates)
        [peak, index] = max(spectrum(candidates));
        peakBin = candidates(index);
        background = spectrum(candidates(abs(candidates-peakBin)>1));
        if isempty(background), background = spectrum(candidates); end
        contrast = peak/max(median(background), eps);
        if peak > 1e-10 && contrast >= 3
            correction = 0;
            if peakBin>1 && peakBin<numel(spectrum)
                values = log(max(spectrum(peakBin-1:peakBin+1),eps));
                divisor = values(1)-2*values(2)+values(3);
                if abs(divisor)>eps
                    correction = max(-0.5,min(0.5,0.5*(values(1)-values(3))/divisor));
                end
            end
            peakHz = (peakBin-1+correction)*fs/count;
        end
    end
    if nargin < 4 || isempty(fitFrequency) || ~isfinite(fitFrequency)
        fitFrequency = peakHz;
    end
    amplitude = NaN; phase = NaN; snr = NaN; thd = NaN;
    fitted = NaN(size(signal)); residual = fitted;
    if isfinite(fitFrequency) && fitFrequency>0 && fitFrequency<fs/2
        basis = [nuisance, sin(2*pi*fitFrequency*time), cos(2*pi*fitFrequency*time)];
        coefficients = basis\signal;
        fitted = basis*coefficients;
        residual = signal-fitted;
        amplitude = hypot(coefficients(3), coefficients(4));
        phase = atan2(coefficients(4), coefficients(3));
        if amplitude>1e-10
            snr = 10*log10(mean((basis(:,3:4)*coefficients(3:4)).^2) / ...
                max(mean(residual.^2),realmin));
            harmonicBasis = basis;
            for harmonic=2:3
                if harmonic*fitFrequency < fs/2
                    harmonicBasis = [harmonicBasis, ...
                        sin(2*pi*harmonic*fitFrequency*time), ...
                        cos(2*pi*harmonic*fitFrequency*time)]; %#ok<AGROW>
                end
            end
            fit = harmonicBasis\signal;
            if numel(fit)>4, thd=100*norm(fit(5:end))/max(norm(fit(3:4)),eps); end
        end
    end
    metrics = struct('time',time,'signal',signal,'frequency',frequency, ...
        'spectrum',spectrum,'frequencyHz',peakHz,'resolutionHz',fs/count, ...
        'peakContrast',contrast,'fitFrequencyHz',fitFrequency, ...
        'amplitude',amplitude,'phaseRad',phase,'snrFitDB',snr, ...
        'thdPercent',thd,'fitted',fitted,'residual',residual);
end
