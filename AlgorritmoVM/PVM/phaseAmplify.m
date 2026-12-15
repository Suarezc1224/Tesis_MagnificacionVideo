% PHASEAMPLIFY(VIDFILE, MAGPHASE, FL, FH, FS, OUTDIR, VARARGIN) 
% 
% Takes input VIDFILE and motion magnifies the motions that are within a
% passband of FL to FH Hz by MAGPHASE times. FS is the videos sampling rate
% and OUTDIR is the output directory. 
%
% Optional arguments:
% attenuateOtherFrequencies (false)
%   - Whether to attenuate frequencies in the stopband  
% pyrType                   ('halfOctave')
%   - Spatial representation to use (see paper)
% sigma                     (0)            
%   - Amount of spatial smoothing (in px) to apply to phases 
% temporalFilter            (FIRWindowBP) 
%   - What temporal filter to use
% 

function outName = phaseAmplify(vidFile, magPhase , fl, fh,fs, outDir, varargin)

    %% Read Video
    vr = VideoReader(vidFile);
    [~, writeTag, ~] = fileparts(vidFile);
    FrameRate = vr.FrameRate;    
    vid = vr.read();
    [h, w, nC, nF] = size(vid);
    
    %% Parse Input
    p = inputParser();

    defaultAttenuateOtherFrequencies = false; %If true, use reference frame phases
    pyrTypes = {'octave', 'halfOctave', 'smoothHalfOctave', 'quarterOctave'}; 
    checkPyrType = @(x) find(ismember(x, pyrTypes));
    defaultPyrType = 'octave';
    defaultSigma = 0;
    defaultTemporalFilter = @FIRWindowBP;
    defaultScale = 1;
    defaultFrames = [1, nF];
    
    addParameter(p, 'attenuateOtherFreq', defaultAttenuateOtherFrequencies, @islogical);
    addParameter(p, 'pyrType', defaultPyrType, checkPyrType);
    addParameter(p,'sigma', defaultSigma, @isnumeric);
    addParameter(p, 'temporalFilter', defaultTemporalFilter);
    addParameter(p, 'scaleVideo', defaultScale);
    addParameter(p, 'guidedRadius', 0, @(x) isnumeric(x) && isscalar(x) && isreal(x) && isfinite(x) && x>=0 && x==fix(x));
    addParameter(p, 'guidedEpsilon', 0.01, @(x) isnumeric(x) && isscalar(x) && isreal(x) && isfinite(x) && x>0);
    addParameter(p, 'gdgifRadius', 0, @(x) isscalar(x) && x>=0 && x==fix(x));
    addParameter(p, 'gdgifMu', 1e-4, @(x) isscalar(x) && isfinite(x) && x>0);
    addParameter(p, 'useFrames', defaultFrames);
    addParameter(p, 'progressFcn', [], ...
        @(f) isempty(f) || isa(f, 'function_handle'));
    
    parse(p, varargin{:});

    refFrame = 1;
    attenuateOtherFreq = p.Results.attenuateOtherFreq;
    pyrType            = p.Results.pyrType;
    sigma              = p.Results.sigma;
    temporalFilter     = p.Results.temporalFilter;
    scaleVideo         = p.Results.scaleVideo;
    frames             = p.Results.useFrames;
    progressFcn        = p.Results.progressFcn;

    %% Compute spatial filters        
    vid = vid(:,:,:,frames(1):frames(2));
    [h, w, nC, nF] = size(vid);
    if (scaleVideo~= 1)
        [h,w] = size(imresize(vid(:,:,1,1), scaleVideo));
    end

    fprintf('Computing spatial filters\n');
    ht = maxSCFpyrHt(zeros(h,w));
    switch pyrType
        case 'octave'
            filters = getFilters([h w], 2.^[0:-1:-ht], 4);
            repString = 'octave';
            fprintf('Using octave bandwidth pyramid\n');        
        case 'halfOctave'            
            filters = getFilters([h w], 2.^[0:-0.5:-ht], 8,'twidth', 0.75);
            repString = 'halfOctave';
            fprintf('Using half octave bandwidth pyramid\n'); 
        case 'smoothHalfOctave'
            filters = getFiltersSmoothWindow([h w], 8, 'filtersPerOctave', 2);           
            repString = 'smoothHalfOctave';
            fprintf('Using half octave pyramid with smooth window.\n');
        case 'quarterOctave'
            filters = getFiltersSmoothWindow([h w], 8, 'filtersPerOctave', 4);
            repString = 'quarterOctave';
            fprintf('Using quarter octave pyramid.\n');
        otherwise 
            error('Invalid Filter Types');
    end

    [croppedFilters, filtIDX] = getFilterIDX(filters);
    numLevels = numel(filters);
    numProcessLevels = max(0, numLevels-2);
    totalSteps = max(1, nF*(2*numProcessLevels+3) + numProcessLevels);
    completedSteps = 0;
    reportProgress(progressFcn, 0, 'Preparando video y piramides');
    
    %% Initialization of motion magnified luma component
    magnifiedLumaFFT = zeros(h,w,nF,'single');
    if p.Results.gdgifRadius>0
        scaleLumaFFT=complex(zeros(h,w,nF,'single'));
        if strcmp(pyrType,'octave'), orientations=4; else, orientations=8; end
    end
    
    buildLevel = @(im_dft, k) ifft2(ifftshift(croppedFilters{k}.* ...
        im_dft(filtIDX{k,1}, filtIDX{k,2})));
    
    reconLevel = @(im_dft, k) 2*(croppedFilters{k}.*fftshift(fft2(im_dft)));


    %% First compute phase differences from reference frame
    fprintf('Moving video to Fourier domain\n');
    vidFFT = zeros(h,w,nF,'single');
    for k = 1:nF
        originalFrame = rgb2ntsc(im2single(vid(:,:,:,k)));
        tVid = imresize(originalFrame(:,:,1), [h w]);
        vidFFT(:,:,k) = single(fftshift(fft2(tVid)));
        completedSteps = completedSteps + 1;
        reportProgress(progressFcn, completedSteps/totalSteps, ...
            'Transformando fotogramas al dominio de Fourier');
    end
    clear vid;

    for level = 2:numLevels-1
        %% Compute phases of level
        % We assume that the video is mostly static
        pyrRef = buildLevel(vidFFT(:,:,refFrame), level);        
        pyrRefPhaseOrig = pyrRef./abs(pyrRef);
        pyrRef = angle(pyrRef);        

        delta = zeros(size(pyrRef,1), size(pyrRef,2) ,nF,'single');
        fprintf('Processing level %d of %d\n', level, numLevels);
           
        
        for frameIDX = 1:nF
            filterResponse = buildLevel(vidFFT(:,:,frameIDX), level);
            pyrCurrent = angle(filterResponse);
            delta(:,:,frameIDX) = single(mod(pi+pyrCurrent-pyrRef,2*pi)-pi);                          
            completedSteps = completedSteps + 1;
            reportProgress(progressFcn, completedSteps/totalSteps, ...
                sprintf('Calculando fase: nivel %d de %d', level-1, numProcessLevels));
        end
        
        
        %% Temporal Filtering
        fprintf('Bandpassing phases\n');
        delta = temporalFilter(delta, fl/fs,fh/fs); 
        completedSteps = completedSteps + 1;
        reportProgress(progressFcn, completedSteps/totalSteps, ...
            'Filtrando temporalmente las fases');


        %% Apply magnification

        fprintf('Applying magnification\n');
        for frameIDX = 1:nF

            phaseOfFrame = delta(:,:,frameIDX);
            originalLevel = buildLevel(vidFFT(:,:,frameIDX),level);
            %% Amplitude Weighted Blur        
            if (sigma~= 0)
                phaseOfFrame = AmplitudeWeightedBlur(phaseOfFrame, abs(originalLevel)+eps, sigma);        
            end

            % Increase phase variation
            phaseOfFrame = magPhase *phaseOfFrame;  
            
            if (attenuateOtherFreq)
                tempOrig = abs(originalLevel).*pyrRefPhaseOrig;
            else
                tempOrig = originalLevel;
            end
            tempTransformOut = exp(1i*phaseOfFrame).*tempOrig; 

            curLevelFrame = reconLevel(tempTransformOut, level);
            if p.Results.gdgifRadius>0
                scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            else
                magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            end
            completedSteps = completedSteps + 1;
            reportProgress(progressFcn, completedSteps/totalSteps, ...
                sprintf('Amplificando fase: nivel %d de %d', level-1, numProcessLevels));
        end



        % Sum all orientations of a scale before filtering its real detail image.
        if p.Results.gdgifRadius>0 && (mod(level-1,orientations)==0 || level==numLevels-1)
            for frameIDX=1:nF
                detail=real(ifft2(ifftshift(scaleLumaFFT(:,:,frameIDX))));
                detail=vmmRowGdgif(detail,p.Results.gdgifRadius,p.Results.gdgifMu);
                magnifiedLumaFFT(:,:,frameIDX)=magnifiedLumaFFT(:,:,frameIDX)+fftshift(fft2(detail));
            end
            scaleLumaFFT(:)=0;
        end
    end
    %% Add unmolested lowpass residual
    level = numel(filters);
    for frameIDX = 1:nF 
        lowpassFrame = vidFFT(filtIDX{level,1},filtIDX{level,2},frameIDX).*croppedFilters{end}.^2;
        magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) + lowpassFrame;    
        completedSteps = completedSteps + 1;
    end
    clear vidFFT;
    vr = VideoReader(vidFile);
    vid = vr.read([frames]);
    res = zeros(h,w,nC,nF,'uint8');
    for k = 1:nF
        magnifiedLuma = real(ifft2(ifftshift(magnifiedLumaFFT(:,:,k))));

        originalFrame = rgb2ntsc(im2single(vid(:,:,:,k)));    
        originalFrame = imresize(originalFrame, [h, w]);
        if p.Results.guidedRadius > 0
            guide = originalFrame(:,:,1);
            change = magnifiedLuma - guide;
            magnifiedLuma = guide + vmmGuidedFilter2D(guide, change, ...
                p.Results.guidedRadius, p.Results.guidedEpsilon);
        end
        outFrame(:,:,1) = magnifiedLuma;
        outFrame(:,:,2:3) = originalFrame(:,:,2:3);
        outFrame = ntsc2rgb(outFrame);        
        %% Put frame in output
        res(:,:,:,k) = im2uint8(outFrame);
        completedSteps = completedSteps + 1;
        reportProgress(progressFcn, min(0.99, completedSteps/totalSteps), ...
            'Reconstruyendo y guardando video');
    end

    outName = sprintf('%s-%s-band%0.2f-%0.2f-sr%d-alpha%d-mp%d-sigma%d-scale%0.2f-frames%d-%d-%s.avi', writeTag, func2str(temporalFilter), fl, fh,fs, magPhase, attenuateOtherFreq, sigma, scaleVideo, frames(1), frames(2), repString);
    if p.Results.guidedRadius > 0
        outName = [outName(1:end-4) sprintf('-GF2D-r%d-eps%.12g.avi', ...
            p.Results.guidedRadius,p.Results.guidedEpsilon)];
    end
    writeVideo(res, FrameRate, fullfile(outDir, outName));   
    reportProgress(progressFcn, 1, 'Procesamiento terminado');
end

function reportProgress(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(min(1, max(0, fraction)), message);
    end
end
