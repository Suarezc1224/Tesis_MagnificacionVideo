% amplify_spatial_lpyr_temporal_ideal(vidFile, outDir, alpha, lambda_c,
%                                     wl, wh, samplingRate, chromAttenuation)
% 
% Spatial Filtering: Laplacian pyramid
% Temporal Filtering: Ideal bandpass
% 
% Copyright (c) 2011-2012 Massachusetts Institute of Technology, 
% Quanta Research Cambridge, Inc.
%
% Authors: Hao-yu Wu, Michael Rubinstein, Eugene Shih, 
% License: Please refer to the LICENCE file
% Date: June 2012
%
function [outName,bytes] = amplify_spatial_lpyr_temporal_ideal(vidFile, outDir ...
    ,alpha, lambda_c, fl, fh ...
    ,samplingRate, chromAttenuation, progressFcn, varargin)
    % Opcionales tras progressFcn: radio GF en píxeles (0 = apagado) y epsilon.
    % Cuarto opcional: struct con MemoriaMB, o filas por FFT (API previa).
    bloque = Inf; mb=0;
    assert(numel(varargin)<=4,'VM:FiltroEVM','Esta función aplica únicamente el pasabanda ideal de EVM.');
    if numel(varargin)==4
        if isstruct(varargin{4})
            mb=varargin{4}.MemoriaMB;
        else
            bloque = varargin{4};
            validateattributes(bloque,{'numeric'},{'scalar','finite','integer','positive'});
        end
        varargin = varargin(1:3);
    end
    [guidedRadius,guidedEpsilon,suffix,etapa] = evmGuidedOptions(varargin{:});

    if nargin < 9
        progressFcn = [];
    end
    

    [~,vidName] = fileparts(vidFile);

    nombreFiltro = 'ideal';
    outName = fullfile(outDir,[vidName '-' nombreFiltro '-from-' num2str(fl) ...
                       '-to-' num2str(fh) '-alpha-' num2str(alpha) ...
                       '-lambda_c-' num2str(lambda_c) '-chromAtn-' ...
                       num2str(chromAttenuation) suffix '.avi']);

    % Read video
    etapa('Lectura');
    vid = VideoReader(vidFile);
    % Extract video info
    vidHeight = vid.Height;
    vidWidth = vid.Width;
    nChannels = 3;
    fr = vid.FrameRate;
    len = vid.NumberOfFrames;
    temp = struct('cdata', zeros(vidHeight, vidWidth, nChannels, 'uint8'), 'colormap', []);

    startIndex = 1;
    endIndex = len;
    bytes=Inf;
    if exist('vmPlanRGB','file') || mb~=0
        muestras=double(vidHeight)*vidWidth*len;
        bytes=vmPlanRGB(mb,128*muestras,9*muestras);
    end
    disco=isfinite(bytes);

    etapa('Escritura');
    vidOut = VideoWriter(outName);
    vidOut.FrameRate = fr;

    vidOut.Quality = 95;
    open(vidOut);
    writerCleanup = onCleanup(@() close(vidOut)); %#ok<NASGU>


    % compute Laplacian pyramid for each frame
    etapa('Otros');
    if ~isempty(progressFcn)
        progressFcn(0, 'Construyendo piramides espaciales');
    end
    [filtered_stack, pind, activos] = build_Lpyr_stack(vidFile, startIndex, endIndex, ...
        @(fraction, message) reportProgress(progressFcn, 0.45*fraction, message), etapa, bytes);

    reportProgress(progressFcn, 0.45, ['Filtro temporal ' nombreFiltro]);
    etapa('FiltradoTemporal');
    filtrar = @(x) ideal_bandpassing(x,3,fl,fh,samplingRate);
    if disco
        filtered_stack.filtrar(filtrar);
    elseif bloque >= size(filtered_stack,1)
        filtered_stack = filtrar(filtered_stack);
    else
        for inicio = 1:bloque:size(filtered_stack,1)
            filas = inicio:min(inicio+bloque-1,size(filtered_stack,1));
            filtered_stack(filas,:,:) = filtrar(filtered_stack(filas,:,:));
        end
    end
    etapa('Otros');
    reportProgress(progressFcn, 0.65, 'Filtro temporal finalizado');


    %% amplify each spatial frequency bands according to Figure 6 of our paper
    etapa('Amplificacion');
    ind = sum(prod(pind,2));
    if disco, ganancias=zeros(ind,1); end
    nLevels = size(pind,1);
    
    delta = lambda_c/8/(1+alpha);
    
    % the factor to boost alpha above the bound we have in the
    % paper. (for better visualization)
    exaggeration_factor = 2;
    
    % compute the representative wavelength lambda for the lowest spatial 
    % freqency band of Laplacian pyramid
    
    lambda = (vidHeight^2 + vidWidth^2).^0.5/3; % 3 is experimental constant

    for l = nLevels:-1:1
      indices = ind-prod(pind(l,:))+1:ind;
      % compute modified alpha for this level
      currAlpha = lambda/delta/8 - 1;
      currAlpha = max(0,currAlpha*exaggeration_factor); % no phase inversion at alpha=0
          
      if disco
          if l~=nLevels && l~=1, ganancias(indices)=min(alpha,currAlpha); end
      elseif (l == nLevels || l == 1) % ignore the highest and lowest frequency band
          filtered_stack(indices,:,:) = 0;
      elseif (currAlpha > alpha)  % representative lambda exceeds lambda_c
          filtered_stack(indices,:,:) = alpha*filtered_stack(indices,:,:);
      else
          filtered_stack(indices,:,:) = currAlpha*filtered_stack(indices,:,:);
      end
      etapa('Otros');
      reportProgress(progressFcn, 0.70, 'Amplificando bandas espaciales');
      
      etapa('Amplificacion');
      ind = ind - prod(pind(l,:));
      % go one level down on pyramid, 
      % representative lambda will reduce by factor of 2
      lambda = lambda/2; 
    end
    
    %% Render on the input video

    % output video
    k = 0;
    for i=startIndex:endIndex
        k = k+1;
        etapa('Lectura');
        temp.cdata = read(vid, i);
        [rgbframe,~] = frame2im(temp);
        rgbframe = im2double(rgbframe);
        frame = rgb2ntsc(rgbframe);

        etapa('Reconstruccion');
        filtered = zeros(vidHeight,vidWidth,3);

        if disco
            plano=zeros(numel(ganancias),3);
            if ~isempty(activos)
                plano(activos,:)=ganancias(activos).*filtered_stack.leer(k);
            end
        else
            plano=filtered_stack(:,:,k);
        end
        filtered(:,:,1) = reconLpyr(plano(:,1),pind);
        filtered(:,:,2) = reconLpyr(plano(:,2),pind)*chromAttenuation;
        filtered(:,:,3) = reconLpyr(plano(:,3),pind)*chromAttenuation;

        if guidedRadius > 0
            etapa('Complemento');
            filtered(:,:,1) = vmmGuidedFilter2D(frame(:,:,1), filtered(:,:,1), guidedRadius, guidedEpsilon);
        end
        etapa('Reconstruccion');
        filtered = filtered+frame;

        frame = ntsc2rgb(filtered);

        frame(frame > 1) = 1;
        frame(frame < 0) = 0;


        etapa('Escritura');
        writeVideo(vidOut,im2uint8(frame));
        etapa('Otros');
        reportProgress(progressFcn, min(0.99, 0.70+0.30*k/max(1,endIndex-startIndex+1)), ...
            'Escribiendo video de salida');
    end

    etapa('Escritura');
    clear writerCleanup;
    etapa('Otros');
    reportProgress(progressFcn, 1, 'Procesamiento terminado');

end

function reportProgress(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(fraction, message);
    end
end
