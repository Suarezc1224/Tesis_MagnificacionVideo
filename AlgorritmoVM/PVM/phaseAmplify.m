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

function [outName,bytes] = phaseAmplify(vidFile, magPhase , fl, fh,fs, outDir, varargin)

    %% Parse Input
    p = inputParser();

    defaultAttenuateOtherFrequencies = false; %If true, use reference frame phases
    pyrTypes = {'octave', 'halfOctave', 'smoothHalfOctave', 'quarterOctave'}; 
    checkPyrType = @(x) find(ismember(x, pyrTypes));
    defaultPyrType = 'octave';
    defaultSigma = 0;
    defaultTemporalFilter = @FIRWindowBP;
    defaultScale = 1;
    addParameter(p,'Etapa',@(~) [],@(f) isa(f,'function_handle'));
    
    addParameter(p, 'attenuateOtherFreq', defaultAttenuateOtherFrequencies, @islogical);
    addParameter(p, 'pyrType', defaultPyrType, checkPyrType);
    addParameter(p,'sigma', defaultSigma, @isnumeric);
    addParameter(p, 'temporalFilter', defaultTemporalFilter, ...
        @(f) isa(f,'function_handle') && ismember(func2str(f), ...
        {'FIRWindowBP','differenceOfButterworths','differenceOfIIR'}));
    addParameter(p, 'scaleVideo', defaultScale);
    addParameter(p, 'guidedRadius', 0, @(x) isnumeric(x) && isscalar(x) && isreal(x) && isfinite(x) && x>=0 && x==fix(x));
    addParameter(p, 'guidedEpsilon', 0.01, @(x) isnumeric(x) && isscalar(x) && isreal(x) && isfinite(x) && x>0);
    addParameter(p, 'gdgifRadius', 0, @(x) isscalar(x) && x>=0 && x==fix(x));
    addParameter(p, 'gdgifMu', 1e-4, @(x) isscalar(x) && isfinite(x) && x>0);
    addParameter(p, 'useFrames', []);
    addParameter(p, 'MemoriaMB', 0);
    addParameter(p, 'progressFcn', [], ...
        @(f) isempty(f) || isa(f, 'function_handle'));
    
    parse(p, varargin{:});
    etapa = p.Results.Etapa;
    etapa('Lectura');
    %% Read Video
    vr = VideoReader(vidFile);
    [~, writeTag, ~] = fileparts(vidFile);
    FrameRate = vr.FrameRate;
    bytes=Inf;
    if exist('vmPlanRGB','file') || p.Results.MemoriaMB~=0
        nEst=max(1,ceil(vr.Duration*FrameRate));
        if ~isempty(p.Results.useFrames), nEst=diff(p.Results.useFrames)+1; end
        pixeles=vr.Height*vr.Width*nEst;
        escala=max(1,p.Results.scaleVideo^2);
        bytes=vmPlanRGB(p.Results.MemoriaMB,52*pixeles*escala, ...
            (20+8*(p.Results.gdgifRadius>0))*pixeles*escala);
    end
    disco=isfinite(bytes);
    if disco
        % Contar por lectura, sin confiar en un redondeo de duración × fps.
        if isempty(p.Results.useFrames)
            nF=0;
            while hasFrame(vr), readFrame(vr); nF=nF+1; end
            vr=VideoReader(vidFile);
        else
            nF=p.Results.useFrames(2);
        end
    else
        vid = vr.read();
        nF = size(vid,4);
    end

    refFrame = 1;
    attenuateOtherFreq = p.Results.attenuateOtherFreq;
    pyrType            = p.Results.pyrType;
    sigma              = p.Results.sigma;
    temporalFilter     = p.Results.temporalFilter;
    filterName = func2str(temporalFilter);
    scaleVideo         = p.Results.scaleVideo;
    frames             = p.Results.useFrames;
    if isempty(frames), frames = [1, nF]; end
    progressFcn        = p.Results.progressFcn;

    %% Compute spatial filters        
    if disco
        for j=1:frames(1)-1, readFrame(vr); end
        h=vr.Height; w=vr.Width; nF=frames(2)-frames(1)+1;
    else
        vid = vid(:,:,:,frames(1):frames(2));
        [h, w, nC, nF] = size(vid);
    end
    if (scaleVideo~= 1)
        [h,w] = size(imresize(zeros(h,w,'uint8'),scaleVideo));
    end

    fprintf('Computing spatial filters\n');
    etapa('Descomposicion');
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
    etapa('Otros');
    reportProgress(progressFcn, 0, 'Preparando video y piramides');
    
    %% Initialization of motion magnified luma component
    magnifiedLumaFFT = espectros(h,w,nF,bytes);
    if p.Results.gdgifRadius>0
        scaleLumaFFT=espectros(h,w,nF,bytes);
        if strcmp(pyrType,'octave'), orientations=4; else, orientations=8; end
    end
    
    buildLevel = @(im_dft, k) ifft2(ifftshift(croppedFilters{k}.* ...
        im_dft(filtIDX{k,1}, filtIDX{k,2})));
    
    reconLevel = @(im_dft, k) 2*(croppedFilters{k}.*fftshift(fft2(im_dft)));


    %% First compute phase differences from reference frame
    fprintf('Moving video to Fourier domain\n');
    vidFFT = espectros(h,w,nF,bytes);
    for k = 1:nF
        etapa('Lectura');
        if disco, rgb=readFrame(vr); else, rgb=vid(:,:,:,k); end
        originalFrame = rgb2ntsc(im2single(rgb));
        tVid = imresize(originalFrame(:,:,1), [h w]);
        etapa('Descomposicion');
        espectro=single(fftshift(fft2(tVid)));
        if disco, vidFFT.guardar(k,espectro); else, vidFFT(:,:,k)=espectro; end
        completedSteps = completedSteps + 1;
        etapa('Otros');
        reportProgress(progressFcn, completedSteps/totalSteps, ...
            'Transformando fotogramas al dominio de Fourier');
    end
    clear vid;

    for level = 2:numLevels-1
        %% Compute phases of level
        % We assume that the video is mostly static
        etapa('Descomposicion');
        pyrRef = buildLevel(plano(vidFFT,refFrame), level);
        etapa('FaseAmplitud');
        pyrRefPhaseOrig = pyrRef./abs(pyrRef);
        pyrRef = angle(pyrRef);        

        if disco
            % Almacenar filas contiguas para el FIR por filas de la referencia.
            delta=vmPilaRGB([size(pyrRef,2) size(pyrRef,1)],'single',false,bytes);
        else
            delta=zeros(size(pyrRef,1),size(pyrRef,2),nF,'single');
        end
        etapa('Otros');
        fprintf('Processing level %d of %d\n', level, numLevels);
           
        
        for frameIDX = 1:nF
            etapa('Descomposicion');
            filterResponse = buildLevel(plano(vidFFT,frameIDX), level);
            etapa('FaseAmplitud');
            pyrCurrent = angle(filterResponse);
            fase=single(mod(pi+pyrCurrent-pyrRef,2*pi)-pi);
            if disco, delta.guardar(frameIDX,fase.'); else, delta(:,:,frameIDX)=fase; end
            completedSteps = completedSteps + 1;
            etapa('Otros');
            reportProgress(progressFcn, completedSteps/totalSteps, ...
                sprintf('Calculando fase: nivel %d de %d', level-1, numProcessLevels));
        end
        
        
        %% Temporal Filtering
        fprintf('Bandpassing phases\n');
        etapa('FiltradoTemporal');
        if disco
            transponer=@(x) permute(x,[2 1 3]);
            delta.filtrar(@(x) transponer(temporalFilter(transponer(x),fl/fs,fh/fs)),size(pyrRef,2));
        else
            delta=temporalFilter(delta,fl/fs,fh/fs);
        end
        completedSteps = completedSteps + 1;
        etapa('Otros');
        reportProgress(progressFcn, completedSteps/totalSteps, ...
            'Filtrando temporalmente las fases');


        %% Apply magnification

        fprintf('Applying magnification\n');
        for frameIDX = 1:nF

            phaseOfFrame=plano(delta,frameIDX);
            if disco, phaseOfFrame=phaseOfFrame.'; end
            etapa('Descomposicion');
            originalLevel = buildLevel(plano(vidFFT,frameIDX),level);
            %% Amplitude Weighted Blur        
            if (sigma~= 0)
                etapa('Suavizado');
                phaseOfFrame = AmplitudeWeightedBlur(phaseOfFrame, abs(originalLevel)+eps, sigma);        
            end

            % Increase phase variation
            etapa('Amplificacion');
            phaseOfFrame = magPhase *phaseOfFrame;  
            
            if (attenuateOtherFreq)
                tempOrig = abs(originalLevel).*pyrRefPhaseOrig;
            else
                tempOrig = originalLevel;
            end
            tempTransformOut = exp(1i*phaseOfFrame).*tempOrig; 

            etapa('Reconstruccion');
            curLevelFrame = reconLevel(tempTransformOut, level);
            if disco
                if p.Results.gdgifRadius>0
                    scaleLumaFFT.sumar(frameIDX,filtIDX{level,1},filtIDX{level,2},curLevelFrame);
                else
                    magnifiedLumaFFT.sumar(frameIDX,filtIDX{level,1},filtIDX{level,2},curLevelFrame);
                end
            elseif p.Results.gdgifRadius>0
                scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    scaleLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            else
                magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX) = ...
                    magnifiedLumaFFT(filtIDX{level,1},filtIDX{level,2},frameIDX)+curLevelFrame;
            end
            completedSteps = completedSteps + 1;
            etapa('Otros');
            reportProgress(progressFcn, completedSteps/totalSteps, ...
                sprintf('Amplificando fase: nivel %d de %d', level-1, numProcessLevels));
        end



        clear delta
        % Sum all orientations of a scale before filtering its real detail image.
        if p.Results.gdgifRadius>0 && (mod(level-1,orientations)==0 || level==numLevels-1)
            etapa('Complemento');
            for frameIDX=1:nF
                detail=real(ifft2(ifftshift(plano(scaleLumaFFT,frameIDX))));
                detail=vmmRowGdgif(detail,p.Results.gdgifRadius,p.Results.gdgifMu);
                if disco
                    magnifiedLumaFFT.sumar(frameIDX,1:h,1:w,fftshift(fft2(detail)));
                else
                    magnifiedLumaFFT(:,:,frameIDX)=magnifiedLumaFFT(:,:,frameIDX)+fftshift(fft2(detail));
                end
            end
            if disco, scaleLumaFFT=espectros(h,w,nF,bytes); else, scaleLumaFFT(:)=0; end
        end
    end
    %% Add unmolested lowpass residual
    etapa('Reconstruccion');
    level = numel(filters);
    for frameIDX = 1:nF 
        iy=filtIDX{level,1}; ix=filtIDX{level,2};
        actual=plano(vidFFT,frameIDX);
        lowpassFrame=actual(iy,ix).*croppedFilters{end}.^2;
        if disco
            magnifiedLumaFFT.sumar(frameIDX,iy,ix,lowpassFrame);
        else
            magnifiedLumaFFT(iy,ix,frameIDX)=magnifiedLumaFFT(iy,ix,frameIDX)+lowpassFrame;
        end
        completedSteps = completedSteps + 1;
    end
    clear vidFFT;
    etapa('Lectura');
    vr = VideoReader(vidFile);
    outName = sprintf('%s-%s-band%0.2f-%0.2f-sr%d-alpha%d-mp%d-sigma%d-scale%0.2f-frames%d-%d-%s.avi', writeTag, filterName, fl, fh,fs, magPhase, attenuateOtherFreq, sigma, scaleVideo, frames(1), frames(2), repString);
    if p.Results.guidedRadius > 0
        outName = [outName(1:end-4) sprintf('-GF2D-r%d-eps%.12g.avi', ...
            p.Results.guidedRadius,p.Results.guidedEpsilon)];
    end
    if disco
        for j=1:frames(1)-1, readFrame(vr); end
        etapa('Escritura');
        escritor=VideoWriter(fullfile(outDir,outName),'Motion JPEG AVI');
        escritor.FrameRate=FrameRate; escritor.Quality=95; open(escritor);
        cerrar=onCleanup(@() close(escritor));
    else
        vid = vr.read(frames);
        res = zeros(h,w,nC,nF,'uint8');
    end
    for k = 1:nF
        etapa('Reconstruccion');
        magnifiedLuma = real(ifft2(ifftshift(plano(magnifiedLumaFFT,k))));

        etapa('Lectura');
        if disco, rgb=readFrame(vr); else, rgb=vid(:,:,:,k); end
        originalFrame = rgb2ntsc(im2single(rgb));
        originalFrame = imresize(originalFrame, [h, w]);
        if p.Results.guidedRadius > 0
            etapa('Complemento');
            guide = originalFrame(:,:,1);
            change = magnifiedLuma - guide;
            magnifiedLuma = guide + vmmGuidedFilter2D(guide, change, ...
                p.Results.guidedRadius, p.Results.guidedEpsilon);
        end
        etapa('Reconstruccion');
        outFrame(:,:,1) = magnifiedLuma;
        outFrame(:,:,2:3) = originalFrame(:,:,2:3);
        outFrame = ntsc2rgb(outFrame);        
        %% Put frame in output
        if disco
            etapa('Escritura');
            writeVideo(escritor,im2uint8(outFrame));
        else
            res(:,:,:,k)=im2uint8(outFrame);
        end
        completedSteps = completedSteps + 1;
        etapa('Otros');
        reportProgress(progressFcn, min(0.99, completedSteps/totalSteps), ...
            'Reconstruyendo y guardando video');
    end

    etapa('Escritura');
    if disco
        clear cerrar
    else
        writeVideo(res, FrameRate, fullfile(outDir, outName));
    end
    etapa('Otros');
    reportProgress(progressFcn, 1, 'Procesamiento terminado');
end

function a=espectros(h,w,n,bytes)
    if isfinite(bytes)
        a=vmPilaRGB([h w],'single',true,bytes);
    else
        a=complex(zeros(h,w,n,'single'));
    end
end

function x=plano(a,j)
    if isa(a,'vmPilaRGB'), x=a.leer(j); else, x=a(:,:,j); end
end

function reportProgress(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(min(1, max(0, fraction)), message);
    end
end
