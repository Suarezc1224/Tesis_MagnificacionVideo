function info = rieszMagnifyVideo(inputFile,outputFile,alpha,lowHz,highHz,varargin)
%RIESZMAGNIFYVIDEO Read, magnify and write a video using the MIT Riesz method.
% info = rieszMagnifyVideo('input.mp4','output.avi',10,0.8,1.2)
% Options: Sigma (2), Levels ([] = all), Overwrite (false), Verbose (true).
% GuidedRadius (0 = off) and GuidedEpsilon (0.01) filter the reconstructed luma increment.
% SamplingRate sets the temporal filter rate in Hz ([] = input frame rate).
% Output .avi uses Motion JPEG AVI; .mp4/.m4v uses MPEG-4 (even dimensions).
% Color: process NTSC/YIQ luminance only, preserve input chrominance. No audio.
p = inputParser;
addParameter(p,'Sigma',2);
addParameter(p,'Levels',[]);
addParameter(p,'GuidedRadius',0);
addParameter(p,'GuidedEpsilon',0.01);
addParameter(p,'SamplingRate',[],@(v) isempty(v)|| ...
    (isnumeric(v)&&isscalar(v)&&isreal(v)&&isfinite(v)&&v>0));
addParameter(p,'Overwrite',false,@(v) islogical(v)&&isscalar(v));
addParameter(p,'Verbose',true,@(v) islogical(v)&&isscalar(v));
addParameter(p,'ProgressFcn',[],@(v) isempty(v)||isa(v,'function_handle'));
addParameter(p,'FrameObserver',[],@(v) isempty(v)||isa(v,'function_handle'));
addParameter(p,'Etapa',@(~) [],@(f) isa(f,'function_handle'));
parse(p,varargin{:});
etapa = p.Results.Etapa;
radius = p.Results.GuidedRadius;
epsilon = p.Results.GuidedEpsilon;
validateattributes(radius,{'numeric'},{'real','scalar','finite','integer','nonnegative'});
validateattributes(epsilon,{'numeric'},{'real','scalar','finite','positive'});
inputFile = char(inputFile); outputFile = char(outputFile);
assert(isfile(inputFile),'Riesz:Input','Input file does not exist: %s',inputFile);
assert(~isfile(outputFile)||p.Results.Overwrite,'Riesz:OutputExists','Output exists: %s',outputFile);
% Canonical paths also catch aliases such as input.avi versus ./input.avi.
inPath = char(java.io.File(inputFile).getCanonicalPath());
outPath = char(java.io.File(outputFile).getCanonicalPath());
assert(~strcmpi(inPath,outPath),'Riesz:SameFile','Input and output must differ.');
[folder,~,extension] = fileparts(outputFile);
assert(isempty(folder)||isfolder(folder),'Riesz:Folder','Output folder does not exist.');
etapa('Lectura');
reader = VideoReader(inputFile);
samplingRate = p.Results.SamplingRate;
if isempty(samplingRate)
    samplingRate = reader.FrameRate;
end
assert(hasFrame(reader),'Riesz:EmptyVideo','Input video contains no frames.');
first = readFrame(reader);
[luminance,chroma] = splitFrame(first);
etapa('Descomposicion');
state = rieszInitialize(luminance,samplingRate,alpha,lowHz,highHz, ...
    'Sigma',p.Results.Sigma,'Levels',p.Results.Levels);
switch lower(extension)
    case '.avi'
        profile = 'Motion JPEG AVI';
    case {'.mp4','.m4v'}
        assert(all(mod(size(luminance),2)==0),'Riesz:EvenSize', ...
            'MPEG-4 requires even dimensions. Use .avi for odd dimensions.');
        profile = 'MPEG-4';
    otherwise
        error('Riesz:Extension','Output must be .avi, .mp4 or .m4v.');
end
etapa('Escritura');
writer = VideoWriter(outputFile,profile);
writer.FrameRate = reader.FrameRate;
writer.Quality = 95;
open(writer);
cleanup = onCleanup(@() close(writer));
timer = tic;
% Preserve frame count; first frame uses the same spatial synthesis baseline.
etapa('Reconstruccion');
baseline = reconNewPyr(state.previous.coefficients,state.previous.sizes);
frame = mergeFrame(baseline,chroma,luminance,radius,epsilon,etapa);
etapa('Escritura');
if ~isempty(p.Results.FrameObserver), p.Results.FrameObserver(frame); end
writeVideo(writer,frame);
etapa('Otros');
count = 1;
totalFrames = max(1, ceil(reader.Duration*reader.FrameRate));
reportProgress(p.Results.ProgressFcn, min(0.99, count/totalFrames), ...
    'Procesando fotogramas con la piramide de Riesz');
while hasFrame(reader)
    etapa('Lectura');
    [luminance,chroma] = splitFrame(readFrame(reader));
    [magnified,state] = rieszProcessFrame(luminance,state,etapa);
    frame = mergeFrame(magnified,chroma,luminance,radius,epsilon,etapa);
    etapa('Escritura');
    if ~isempty(p.Results.FrameObserver), p.Results.FrameObserver(frame); end
    writeVideo(writer,frame);
    etapa('Otros');
    count = count+1;
    reportProgress(p.Results.ProgressFcn, min(0.99, count/totalFrames), ...
        'Procesando fotogramas con la piramide de Riesz');
    if p.Results.Verbose && mod(count,100)==0
        fprintf('Riesz: %d frames processed\n',count);
    end
end
etapa('Escritura');
clear cleanup; % Close before returning; the callback also runs on errors.
etapa('Otros');
info = struct('inputFile',inPath,'outputFile',outPath,...
    'frames',count,'fps',reader.FrameRate,'samplingRate',samplingRate,'alpha',alpha, ...
    'bandHz',[lowHz highHz],'sigma',p.Results.Sigma,'levels',state.levels, ...
    'guidedRadius',radius,'guidedEpsilon',epsilon,'elapsedSeconds',toc(timer),'profile',profile);
if p.Results.Verbose
    fprintf('Riesz: %d frames, %.2f s. Output: %s\n',count,info.elapsedSeconds,outPath);
end
end

function reportProgress(progressFcn, fraction, message)
if ~isempty(progressFcn)
    progressFcn(min(1,max(0,fraction)),message);
end
end

function [y,chroma] = splitFrame(frame)
frame = im2single(frame);
if size(frame,3)==3
    yiq = rgb2ntsc(frame);
    y = single(yiq(:,:,1)); chroma = single(yiq(:,:,2:3));
else
    y = frame; chroma = [];
end
end

function frame = mergeFrame(y,chroma,guide,radius,epsilon,etapa)
if radius > 0
    etapa('Complemento');
    y = guide + vmmGuidedFilter2D(guide,y-guide,radius,epsilon);
end
etapa('Reconstruccion');
if isempty(chroma)
    frame = y;
else
    frame = ntsc2rgb(cat(3,y,chroma));
end
frame = im2uint8(min(max(frame,0),1));
end
