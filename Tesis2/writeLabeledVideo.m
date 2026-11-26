function writeLabeledVideo(source, destination, label, progressFcn)
%WRITELABELEDVIDEO Export a preview with a small permanent parameter label.
% Uses MATLAB graphics; Computer Vision Toolbox is not required.
    if nargin < 4, progressFcn = []; end
    reader = VideoReader(source);
    width = reader.Width;
    height = reader.Height;
    fontSize = max(6, min(11, floor(width/65)));
    charsPerLine = max(12, floor((width-12)/(fontSize*0.65)));
    words = strsplit(label, ' | ');
    lines = {words{1}};
    for k = 2:numel(words)
        candidate = [lines{end} ' | ' words{k}];
        if numel(candidate) > charsPerLine
            lines{end+1} = words{k}; %#ok<AGROW>
        else
            lines{end} = candidate;
        end
    end
    stripHeight = ceil((fontSize+5)*numel(lines)+8);
    canvas = figure('Visible', 'off', 'Color', 'black', ...
        'Units', 'pixels', 'Position', [1 1 width stripHeight], ...
        'MenuBar', 'none', 'ToolBar', 'none', 'InvertHardcopy', 'off');
    canvasCleanup = onCleanup(@() delete(canvas)); %#ok<NASGU>
    ax = axes(canvas, 'Position', [0 0 1 1], 'Visible', 'off', ...
        'XLim', [0 width], 'YLim', [0 stripHeight]);
    text(ax, 5, stripHeight-4, strjoin(lines, newline), ...
        'Interpreter', 'none', 'Color', 'white', 'FontName', 'Consolas', ...
        'FontUnits', 'pixels', 'FontSize', fontSize, ...
        'VerticalAlignment', 'top');
    strip = print(canvas, '-RGBImage', '-r0');
    strip = imresize(strip, [stripHeight width]);
    % Keep the complete label readable even for very small input videos.
    outputHeight = max(height, stripHeight);
    writer = VideoWriter(destination, 'Motion JPEG AVI');
    writer.FrameRate = reader.FrameRate;
    writer.Quality = 95;
    open(writer);
    writerCleanup = onCleanup(@() close(writer)); %#ok<NASGU>
    count = 0;
    total = max(1, ceil(reader.Duration*reader.FrameRate));
    while hasFrame(reader)
        frame = readFrame(reader);
        if size(frame, 3) == 1, frame = repmat(frame, 1, 1, 3); end
        output = zeros(outputHeight, width, 3, 'uint8');
        output(1:height,:,:) = frame;
        output(end-stripHeight+1:end,:,:) = strip;
        writeVideo(writer, output);
        count = count+1;
        if ~isempty(progressFcn)
            progressFcn(min(1, count/total), 'Guardando video con parametros');
        end
    end
end
