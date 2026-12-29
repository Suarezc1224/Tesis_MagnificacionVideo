function vmmWriteMagnifiedVideo(state, outputSpectrum, outputPath, progressFcn, etapa)
%VMMWRITEMAGNIFIEDVIDEO Reconstruct luminance and preserve source chroma.
    if nargin < 5, etapa = @(~) []; end
    if nargin < 4
        progressFcn = [];
    end
    etapa('Lectura');
    reader = VideoReader(state.videoPath);
    etapa('Escritura');
    writer = VideoWriter(outputPath, 'Motion JPEG AVI');
    writer.FrameRate = state.frameRate;
    writer.Quality = 95;
    open(writer);
    writerCleanup = onCleanup(@() close(writer));
    frameIndex = 0;
    totalFrames = max(1, state.frameCount);
    while hasFrame(reader)
        etapa('Lectura');
        sourceFrame = readFrame(reader);
        frameIndex = frameIndex + 1;
        etapa('Reconstruccion');
        outputLuma = real(ifft2(ifftshift( ...
            outputSpectrum(:, :, frameIndex))));
        if ~isequal(size(outputLuma), state.sourceSize)
            outputLuma = imresize(outputLuma, state.sourceSize);
        end
        outputLuma = min(max(outputLuma, 0), 1);
        if size(sourceFrame, 3) == 3
            etapa('Lectura');
            sourceYiq = rgb2ntsc(im2single(sourceFrame));
            etapa('Reconstruccion');
            outputFrame = ntsc2rgb(cat(3, outputLuma, sourceYiq(:, :, 2:3)));
        else
            outputFrame = repmat(outputLuma, 1, 1, 3);
        end
        etapa('Escritura');
        writeVideo(writer, im2uint8(min(max(outputFrame, 0), 1)));
        etapa('Otros');
        if ~isempty(progressFcn)
            progressFcn(min(0.99, frameIndex / totalFrames), ...
                'Reconstruyendo y escribiendo el video');
        end
    end
    etapa('Escritura');
    clear writerCleanup;
    etapa('Otros');
    if ~isempty(progressFcn)
        progressFcn(1, 'Video guardado');
    end
end
