% Temporary smoke checks; no project source or existing results are changed.
workspace = fileparts(fileparts(mfilename('fullpath')));
scratch = tempname;
mkdir(scratch);
scratchCleanup = onCleanup(@() rmdir(scratch, 's'));
source = fullfile(scratch, 'synthetic.avi');
writer = VideoWriter(source, 'Motion JPEG AVI');
writer.FrameRate = 12;
open(writer);
[x, y] = meshgrid(1:96, 1:64);
for k = 1:24
    shift = 0.4*sin(2*pi*1.5*(k-1)/12);
    gray = uint8(127+70*cos(2*pi*(x-shift)/16).*exp(-((y-32)/22).^2));
    writeVideo(writer, repmat(gray, 1, 1, 3));
end
close(writer);
baselinePath = path;
for variant = {'Filtros', 'Evaluacion'}
    root = fullfile(workspace, 'Tesis3', variant{1}, 'codigo');
    path(baselinePath);
    addpath(root);
    addpath(genpath(fullfile(root, 'vidmag-master')));
    addpath(genpath(fullfile(root, 'Riesz_Matlab')));
    addpath(genpath(fullfile(root, 'methods')));
    fprintf('\nVARIANT %s\n', variant{1});
    for method = 1:7
        output = fullfile(scratch, sprintf('%s_%d.avi', variant{1}, method));
        try
            switch method
                case 1
                    amplify_spatial_lpyr_temporal_ideal(source, scratch, 1, 16, 1, 2, 12, 0);
                case 2
                    amplify_spatial_lpyr_temporal_butter(source, scratch, 1, 16, 1, 2, 12, 0);
                case 3
                    amplify_spatial_lpyr_temporal_iir(source, scratch, 1, 16, 0.4, 0.05, 0);
                case 4
                    phaseAmplify(source, 1, 1, 2, 12, scratch, 'pyrType', 'halfOctave');
                case 5
                    bilateralVideoMagnification(source, output, 1, 1.5, 12, 0.25);
                case 6
                    jerkAwareVideoAccelerationMagnification(source, output, 1, 1.5, 12, 1);
                case 7
                    handheldPhaseMagnification(source, output, 1, 1, 2, 12, [20 15 25 25]);
            end
            fprintf('METHOD %d PASS\n', method);
        catch exception
            fprintf('METHOD %d FAIL %s: %s\n', method, exception.identifier, exception.message);
        end
    end
    try
        output = fullfile(scratch, [variant{1} '_riesz.avi']);
        rieszMagnifyVideo(source, output, 1, 1, 2, 'SamplingRate', 12, 'Verbose', false);
        fprintf('RIESZ PASS\n');
    catch exception
        fprintf('RIESZ FAIL %s: %s\n', exception.identifier, exception.message);
    end
    try
        output = fullfile(scratch, [variant{1} '_label.avi']);
        writeLabeledVideo(source, output, 'EVM | alpha1 | filterButterworth | fs12');
        reader = VideoReader(output);
        assert(reader.FrameRate == 12);
        frameCount = 0;
        while hasFrame(reader)
            frame = readFrame(reader);
            frameCount = frameCount+1;
        end
        assert(frameCount == 24);
        assert(reader.Width == 96);
        fprintf('LABEL PASS frames=%d inputHeight=64 outputHeight=%d\n', frameCount, reader.Height);
    catch exception
        fprintf('LABEL FAIL %s: %s\n', exception.identifier, exception.message);
    end
end
path(baselinePath);
fprintf('TESIS3_VERIFICATION_FINISHED\n');
