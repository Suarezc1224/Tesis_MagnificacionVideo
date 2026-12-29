% [LPYR_STACK, pind] = build_Lpyr_stack(VID_FILE, START_INDEX, END_INDEX)
% 
% Apply Laplacian pyramid decomposition on vidFile from startIndex to
% endIndex
% 
% LPYR_STACK: stack of Laplacian pyramid of each frame 
% the second dimension is the color channel
% the third dimension is the time
%
% pind: see buildLpyr function in matlabPyrTools library
% 
% Copyright (c) 2011-2012 Massachusetts Institute of Technology, 
% Quanta Research Cambridge, Inc.
%
% Authors: Hao-yu Wu, Michael Rubinstein, Eugene Shih, 
% License: Please refer to the LICENCE file
% Date: June 2012
%
function [Lpyr_stack, pind, activos] = build_Lpyr_stack(vidFile, startIndex, endIndex, progressFcn, etapa, bytes)
    if nargin<6, bytes=Inf; end
    if nargin < 5, etapa = @(~) []; end

    if nargin < 4
        progressFcn = [];
    end

    % Read video
    etapa('Lectura');
    vid = VideoReader(vidFile);
    % Extract video info
    vidHeight = vid.Height;
    vidWidth = vid.Width;
    nChannels = 3;
    temp = struct('cdata', zeros(vidHeight, vidWidth, nChannels, 'uint8'), 'colormap', []);


    % firstFrame
    temp.cdata = read(vid, startIndex);
    [rgbframe,~] = frame2im(temp);
    rgbframe = im2double(rgbframe);
    frame = rgb2ntsc(rgbframe);

    etapa('Descomposicion');
    [pyr,pind] = buildLpyr(frame(:,:,1),'auto');

    nFrames = endIndex - startIndex + 1;
    activos=[];
    if isfinite(bytes)
        % El ideal anula el primer y último nivel antes de reconstruir.
        activos=prod(pind(1,:))+1:size(pyr,1)-prod(pind(end,:));
        Lpyr_stack=vmPilaRGB([numel(activos) 3],'double',false,bytes);
    else
        Lpyr_stack=zeros(size(pyr,1),3,nFrames);
    end
    plano=zeros(size(pyr,1),3);
    plano(:,1)=pyr;
    for c=2:3, plano(:,c)=buildLpyr(frame(:,:,c),'auto'); end
    if isfinite(bytes)
        Lpyr_stack.guardar(1,plano(activos,:));
    else
        Lpyr_stack(:,:,1)=plano;
    end
    etapa('Otros');
    if ~isempty(progressFcn)
        progressFcn(1/nFrames, 'Construyendo piramides espaciales');
    end

    k = 1;
    for i=startIndex+1:endIndex
            k = k+1;
            etapa('Lectura');
            temp.cdata = read(vid, i);
            [rgbframe,~] = frame2im(temp);

            rgbframe = im2double(rgbframe);
            frame = rgb2ntsc(rgbframe);

            etapa('Descomposicion');
            for c=1:3, plano(:,c)=buildLpyr(frame(:,:,c),'auto'); end
            if isfinite(bytes)
                Lpyr_stack.guardar(k,plano(activos,:));
            else
                Lpyr_stack(:,:,k)=plano;
            end
            etapa('Otros');
            if ~isempty(progressFcn)
                progressFcn(k/nFrames, 'Construyendo piramides espaciales');
            end
    end
end
