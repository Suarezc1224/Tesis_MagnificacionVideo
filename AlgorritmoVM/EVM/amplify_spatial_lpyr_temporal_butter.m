% amplify_spatial_lpyr_temporal_butter(vidFile, outDir, alpha, lambda_c, 
%                                      fl, fh, samplingRate, chromAttenuation)
% 
% Spatial Filtering: Laplacian pyramid
% Temporal Filtering: substraction of two butterworth lowpass filters
%                     with cutoff frequencies fh and fl
% 
% Copyright (c) 2011-2012 Massachusetts Institute of Technology, 
% Quanta Research Cambridge, Inc.
%
% Authors: Hao-yu Wu, Michael Rubinstein, Eugene Shih, 
% License: Please refer to the LICENCE file
% Date: June 2012
%
function outName = amplify_spatial_lpyr_temporal_butter(vidFile, outDir ...
    ,alpha, lambda_c, fl, fh ...
    ,samplingRate, chromAttenuation, progressFcn, varargin)
    % Opcionales tras progressFcn: radio GF en píxeles (0 = apagado) y epsilon.
    [guidedRadius,guidedEpsilon,suffix,etapa] = evmGuidedOptions(varargin{:});

    if nargin < 9
        progressFcn = [];
    end
    
    [low_a, low_b] = butter(1, 2*fl/samplingRate, 'low');
    [high_a, high_b] = butter(1, 2*fh/samplingRate, 'low');

    [~,vidName] = fileparts(vidFile);

    outName = fullfile(outDir,[vidName '-butter-from-' num2str(fl) '-to-' ...
        num2str(fh) '-alpha-' num2str(alpha) '-lambda_c-' num2str(lambda_c) ...
        '-chromAtn-' num2str(chromAttenuation) suffix '.avi']);

    % Read video
    etapa('Lectura');
    vid = VideoReader(vidFile);
    % Extract video info
    vidHeight = vid.Height;
    vidWidth = vid.Width;
    nChannels = 3;
    fr = vid.FrameRate;
    len = vid.NumberOfFrames;
    temp = struct('cdata', ...
		  zeros(vidHeight, vidWidth, nChannels, 'uint8'), ...
		  'colormap', []);

    startIndex = 1;
    endIndex = len;

    etapa('Escritura');
    vidOut = VideoWriter(outName);
    vidOut.FrameRate = fr;

    vidOut.Quality = 95;
    open(vidOut);
    writerCleanup = onCleanup(@() close(vidOut)); %#ok<NASGU>

    % firstFrame
    etapa('Lectura');
    temp.cdata = read(vid, startIndex);
    [rgbframe,~] = frame2im(temp);
    rgbframe = im2double(rgbframe);
    frame = rgb2ntsc(rgbframe);

    etapa('Descomposicion');
    [pyr,pind] = buildLpyr(frame(:,:,1),'auto');
    pyr = repmat(pyr,[1 3]);
    [pyr(:,2),~] = buildLpyr(frame(:,:,2),'auto');
    [pyr(:,3),~] = buildLpyr(frame(:,:,3),'auto');
    etapa('FiltradoTemporal');
    lowpass1 = pyr;
    lowpass2 = pyr;
    pyr_prev = pyr;
    
    output = rgbframe;
    etapa('Escritura');
    writeVideo(vidOut,im2uint8(output));
    etapa('Otros');
    reportProgress(progressFcn, 0, 'Preparando filtro Butterworth');

    nLevels = size(pind,1);

    for i=startIndex+1:endIndex
        
            progmeter(i-startIndex,endIndex - startIndex + 1);
        
            etapa('Lectura');
            temp.cdata = read(vid, i);
            [rgbframe,~] = frame2im(temp);

            rgbframe = im2double(rgbframe);
            frame = rgb2ntsc(rgbframe);
            
            etapa('Descomposicion');
            [pyr(:,1),~] = buildLpyr(frame(:,:,1),'auto');
            [pyr(:,2),~] = buildLpyr(frame(:,:,2),'auto');
            [pyr(:,3),~] = buildLpyr(frame(:,:,3),'auto');

            %% temporal filtering
            etapa('FiltradoTemporal');
            lowpass1 = (-high_b(2) .* lowpass1 + high_a(1).*pyr + ...
			high_a(2).*pyr_prev)./high_b(1);
            lowpass2 = (-low_b(2) .* lowpass2 + low_a(1).*pyr + ...
			low_a(2).*pyr_prev)./low_b(1);
          
            filtered = (lowpass1 - lowpass2);
            
            pyr_prev = pyr;     
            
            %% amplify each spatial frequency bands according to Figure 6 of our paper
            etapa('Amplificacion');
            ind = size(pyr,1);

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
              
              if (l == nLevels || l == 1) % ignore the highest and lowest frequency band
                  filtered(indices,:) = 0;
              elseif (currAlpha > alpha)  % representative lambda exceeds lambda_c
                  filtered(indices,:) = alpha*filtered(indices,:);
              else
                  filtered(indices,:) = currAlpha*filtered(indices,:);
              end

              ind = ind - prod(pind(l,:));
              % go one level down on pyramid, 
              % representative lambda will reduce by factor of 2
              lambda = lambda/2; 
            end
            
            
            %% Render on the input video
            etapa('Reconstruccion');
            output = zeros(size(frame));
            
            output(:,:,1) = reconLpyr(filtered(:,1),pind);
            output(:,:,2) = reconLpyr(filtered(:,2),pind);
            output(:,:,3) = reconLpyr(filtered(:,3),pind);

            output(:,:,2) = output(:,:,2)*chromAttenuation; 
            output(:,:,3) = output(:,:,3)*chromAttenuation;

            if guidedRadius > 0
                etapa('Complemento');
                output(:,:,1) = vmmGuidedFilter2D(frame(:,:,1), output(:,:,1), guidedRadius, guidedEpsilon);
            end
            etapa('Reconstruccion');
            output = frame + output;
            
            output = ntsc2rgb(output); 
%             filtered = rgbframe + filtered.*mask;

            output(output > 1) = 1;
            output(output < 0) = 0;

            etapa('Escritura');
            writeVideo(vidOut,im2uint8(output));
            etapa('Otros');
            reportProgress(progressFcn, min(0.99, (i-startIndex)/max(1,endIndex-startIndex)), ...
                'Filtrando y escribiendo fotogramas');
                  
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
