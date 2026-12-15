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
function outName = amplify_spatial_lpyr_temporal_ideal(vidFile, outDir ...
    ,alpha, lambda_c, fl, fh ...
    ,samplingRate, chromAttenuation, progressFcn, varargin)
    % Opcionales tras progressFcn: radio GF en píxeles (0 = apagado) y epsilon.
    [guidedRadius,guidedEpsilon,suffix] = evmGuidedOptions(varargin{:});

    if nargin < 9
        progressFcn = [];
    end
    

    [~,vidName] = fileparts(vidFile);

    outName = fullfile(outDir,[vidName '-ideal-from-' num2str(fl) ...
                       '-to-' num2str(fh) '-alpha-' num2str(alpha) ...
                       '-lambda_c-' num2str(lambda_c) '-chromAtn-' ...
                       num2str(chromAttenuation) suffix '.avi']);

    % Read video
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

    vidOut = VideoWriter(outName);
    vidOut.FrameRate = fr;

    vidOut.Quality = 95;
    open(vidOut);
    writerCleanup = onCleanup(@() close(vidOut)); %#ok<NASGU>


    % compute Laplacian pyramid for each frame
    if ~isempty(progressFcn)
        progressFcn(0, 'Construyendo piramides espaciales');
    end
    [pyr_stack, pind] = build_Lpyr_stack(vidFile, startIndex, endIndex, ...
        @(fraction, message) reportProgress(progressFcn, 0.45*fraction, message));

    % save the result for convenience

    % save(['pyrStack_' vidName '.mat'],'pyr_stack','pind','-v7.3');

    reportProgress(progressFcn, 0.45, 'Aplicando filtro temporal ideal');
    filtered_stack = ideal_bandpassing(pyr_stack, 3, fl, fh, samplingRate);
    reportProgress(progressFcn, 0.65, 'Filtro temporal finalizado');


    %% amplify each spatial frequency bands according to Figure 6 of our paper
    ind = size(pyr_stack(:,1,1),1);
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
          
      if (l == nLevels || l == 1) % ignore the highest and lowest frequency band
          filtered_stack(indices,:,:) = 0;
      elseif (currAlpha > alpha)  % representative lambda exceeds lambda_c
          filtered_stack(indices,:,:) = alpha*filtered_stack(indices,:,:);
      else
          filtered_stack(indices,:,:) = currAlpha*filtered_stack(indices,:,:);
      end
      reportProgress(progressFcn, 0.70, 'Amplificando bandas espaciales');
      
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
        temp.cdata = read(vid, i);
        [rgbframe,~] = frame2im(temp);
        rgbframe = im2double(rgbframe);
        frame = rgb2ntsc(rgbframe);

        filtered = zeros(vidHeight,vidWidth,3);

        filtered(:,:,1) = reconLpyr(filtered_stack(:,1,k),pind);
        filtered(:,:,2) = reconLpyr(filtered_stack(:,2,k),pind)*chromAttenuation;
        filtered(:,:,3) = reconLpyr(filtered_stack(:,3,k),pind)*chromAttenuation;

        if guidedRadius > 0
            filtered(:,:,1) = vmmGuidedFilter2D(frame(:,:,1), filtered(:,:,1), guidedRadius, guidedEpsilon);
        end
        filtered = filtered+frame;

        frame = ntsc2rgb(filtered);

        frame(frame > 1) = 1;
        frame(frame < 0) = 0;


        writeVideo(vidOut,im2uint8(frame));
        reportProgress(progressFcn, min(0.99, 0.70+0.30*k/max(1,endIndex-startIndex+1)), ...
            'Escribiendo video de salida');
    end

    clear writerCleanup;
    reportProgress(progressFcn, 1, 'Procesamiento terminado');

end

function reportProgress(progressFcn, fraction, message)
    if ~isempty(progressFcn)
        progressFcn(fraction, message);
    end
end
