function state = vmmReadVideoFFT(videoPath, samplingRate, scale, progressFcn)
%VMMREADVIDEOFFT Read luminance frames and store shifted FFTs as single.
% Frames are processed in sequence; decoded RGB frames are not retained.
    if nargin < 2 || isempty(samplingRate)
        reader = VideoReader(videoPath);
        samplingRate = reader.FrameRate;
    else
        reader = VideoReader(videoPath);
    end
    if nargin < 3 || isempty(scale)
        scale = 1;
    end
    if nargin < 4
        progressFcn = [];
    end
    validateattributes(samplingRate, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive'});
    validateattributes(scale, {'numeric'}, ...
        {'scalar', 'real', 'finite', 'positive', '<=', 1});
    if ~hasFrame(reader)
        error('VMM:EmptyVideo', 'Input video has no readable frames.');
    end

    firstFrame = readFrame(reader);
    firstLuma = vmmLuminance(firstFrame);
    sourceSize = size(firstLuma);
    processSize = max([16 16], round(sourceSize .* scale));
    if ~isequal(sourceSize,processSize)
        firstLuma = imresize(firstLuma, processSize);
    end
    estimatedFrames = max(1, ceil(reader.Duration * reader.FrameRate));
    spectrum = complex(zeros(processSize(1), processSize(2), ...
        estimatedFrames, 'single'));
    spectrum(:, :, 1) = fftshift(fft2(firstLuma));
    count = 1;
    if ~isempty(progressFcn)
        progressFcn(0.01, 'Leyendo fotogramas y calculando FFT');
    end
    while hasFrame(reader)
        frame = readFrame(reader);
        luma = vmmLuminance(frame);
        if ~isequal(sourceSize,processSize)
            luma = imresize(luma, processSize);
        end
        count = count + 1;
        if count > size(spectrum, 3)
            spectrum(:, :, count) = complex(zeros(processSize, 'single'));
        end
        spectrum(:, :, count) = fftshift(fft2(luma));
        if ~isempty(progressFcn) && mod(count, 5) == 0
            progressFcn(0.05 * count / estimatedFrames, ...
                'Leyendo fotogramas y calculando FFT');
        end
    end
    spectrum = spectrum(:, :, 1:count);
    state = struct('videoPath', videoPath, 'spectrum', spectrum, ...
        'frameCount', count, 'sourceSize', sourceSize, ...
        'processSize', processSize, 'scale', scale, ...
        'frameRate', reader.FrameRate, 'samplingRate', samplingRate);
end

function luma = vmmLuminance(frame)
    if size(frame, 3) == 3
        yiq = rgb2ntsc(im2single(frame));
        luma = yiq(:, :, 1);
    else
        luma = im2single(frame);
    end
end
