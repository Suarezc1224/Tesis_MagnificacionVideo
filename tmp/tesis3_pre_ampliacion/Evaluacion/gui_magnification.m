% GUI_MAGNIFICATION Interfaz para magnificacion Euleriana de video.
% Ejecute este archivo desde MATLAB para abrir la interfaz.
%
% La interfaz integra los algoritmos de vidmag-master, Riesz_Matlab y los
% métodos añadidos en methods. El progreso se informa en porcentaje y los
% videos de entrada/salida solo se decodifican al solicitar reproducción.



function gui_magnification()
    projectRoot = fileparts(mfilename('fullpath'));
    resultsRoot = fullfile(fileparts(projectRoot), 'resultados');
    quasiRealtimeFactor = 2; % Offline above 2x video duration; edit to configure.
    vidmagRoot = resolveToolFolder(projectRoot, 'vidmag-master');
    rieszRoot = resolveToolFolder(projectRoot, 'Riesz_Matlab');
    methodsRoot = fullfile(projectRoot, 'methods');

    % Se agregan los arboles completos para incluir Linear, PhaseBased,
    % Filters, matlabPyrTools, pyrToolsExt y las funciones Riesz.
    if isfolder(vidmagRoot)
        addpath(genpath(vidmagRoot));
    end
    if isfolder(rieszRoot)
        addpath(genpath(rieszRoot));
    end
    if isfolder(methodsRoot)
        addpath(genpath(methodsRoot));
    end

    previewRoot = createTemporaryOutputFolder(tempdir);
    previewTimers = cell(1, 3);
    previewStates = cell(1, 3);
    tabData = cell(1, 3);

    fig = uifigure( ...
        'Name', 'Magnificación de Video Euleriana - Universidad de Cuenca', ...
        'Position', [100 80 1280 820], ...
        'WindowState', 'maximized', ...
        'AutoResizeChildren', 'off', ...
        'Color', [0.96 0.97 0.98], ...
        'CloseRequestFcn', @closeApplication, ...
        'DeleteFcn', @(~, ~) removeTemporaryOutputFolder(previewRoot));

    mainGrid = uigridlayout(fig, [2 1]);
    mainGrid.RowHeight = {48, '1x'};
    mainGrid.Padding = [6 6 6 6];
    mainGrid.RowSpacing = 4;

    headerPanel = uipanel(mainGrid, ...
        'BackgroundColor', [0.04 0.22 0.38], ...
        'BorderType', 'none');
    headerPanel.Layout.Row = 1;
    headerGrid = uigridlayout(headerPanel, [1 2]);
    headerGrid.ColumnWidth = {65, '1x'};
    headerGrid.Padding = [6 3 6 3];
    headerGrid.ColumnSpacing = 16;

    logoContainer = uipanel(headerGrid, ...
        'BackgroundColor', [1 1 1], ...
        'BorderType', 'line');
    logoContainer.Layout.Column = 1;
    try
        logoPath = fullfile(projectRoot, 'u_cuenca_logo.png');
        if ~isfile(logoPath)
            error('GUI:LogoMissing', 'No se encontró u_cuenca_logo.png.');
        end
        uiimage(logoContainer, ...
            'ImageSource', logoPath, ...
            'ScaleMethod', 'fit', ...
            'Position', [2 2 60 36]);
    catch
        uilabel(logoContainer, ...
            'Text', 'Logo UCuenca', ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'center', ...
            'FontWeight', 'bold', ...
            'FontColor', [0.04 0.22 0.38], ...
            'Position', [2 2 60 36]);
    end

    uilabel(headerGrid, ...
        'Text', 'Universidad de Cuenca - Magnificación de Video Euleriana', ...
        'FontSize', 16, ...
        'FontWeight', 'bold', ...
        'FontColor', [1 1 1], ...
        'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'center', ...
        'WordWrap', 'on');

    tabs = uitabgroup(mainGrid);
    tabs.Layout.Row = 2;
    evmTab = uitab(tabs, 'Title', 'Eulerian Video Magnification (EVM)');
    phaseTab = uitab(tabs, 'Title', 'Phase-Based EVM');
    rieszTab = uitab(tabs, 'Title', 'Riesz Pyramid Magnification');

    tabData{1} = buildEvmTab(evmTab);
    tabData{2} = buildPhaseTab(phaseTab);
    tabData{3} = buildRieszTab(rieszTab);
    fig.SizeChangedFcn = @resizeInterface;
    resizeInterface();

    function resizeInterface(~, ~)
        narrow = fig.Position(3) < 900;
        for n = 1:numel(tabData)
            data = tabData{n};
            if isempty(data), continue; end
            params = findall(data.parameterPanel, 'Type', 'uigridlayout');
            params.Scrollable = 'on';
            if n == 1
                parameterHeight = 112;
            elseif n == 2
                parameterHeight = 104;
            else
                parameterHeight = 84;
            end
            if narrow
                data.actionGrid.ColumnWidth = {'1x', '1x', 18, 100, '1x'};
                data.previewGrid.ColumnWidth = {'1x'};
                data.previewGrid.RowHeight = {'1x', '1x'};
                data.inputPanel.Layout.Row = 1;
                data.inputPanel.Layout.Column = 1;
                data.outputPanel.Layout.Row = 2;
                data.outputPanel.Layout.Column = 1;
                if n == 3
                    params.ColumnWidth = {90, 90, 90, 90, 90, 90};
                else
                    params.ColumnWidth = {105, 140, 92, 100, 92, 100, 100, 100};
                end
            else
                data.actionGrid.ColumnWidth = {145, 165, 18, 100, 135};
                data.previewGrid.RowHeight = {'1x'};
                data.previewGrid.ColumnWidth = {'1x', '1x'};
                data.inputPanel.Layout.Row = 1;
                data.inputPanel.Layout.Column = 1;
                data.outputPanel.Layout.Row = 1;
                data.outputPanel.Layout.Column = 2;
                if n == 3
                    params.ColumnWidth = {90, '1x', 90, '1x', 90, '1x'};
                else
                    params.ColumnWidth = {105, '1x', 92, '1x', 92, '1x', 100, '1x'};
                end
            end
            data.tabGrid.RowHeight = {30, parameterHeight, 30, '1x'};
        end
    end

    function data = buildBaseTab(tab, algorithmName, runLabel, runCallback)
        tabGrid = uigridlayout(tab, [4 1]);
        tabGrid.RowHeight = {30, 112, 30, '1x'};
        tabGrid.Padding = [6 6 6 6];
        tabGrid.RowSpacing = 4;

        fileGrid = uigridlayout(tabGrid, [1 2]);
        fileGrid.Layout.Row = 1;
        fileGrid.ColumnWidth = {150, '1x'};
        fileGrid.Padding = [0 0 0 0];
        fileGrid.ColumnSpacing = 8;
        browseButton = uibutton(fileGrid, 'push', ...
            'Text', 'Seleccionar video...', ...
            'ButtonPushedFcn', @(~, ~) selectInputVideo(algorithmName));
        browseButton.Layout.Column = 1;
        pathField = uieditfield(fileGrid, 'text', ...
            'Editable', 'off', ...
            'Placeholder', 'Seleccione un archivo MP4, AVI o MOV');
        pathField.Layout.Column = 2;

        parameterPanel = uipanel(tabGrid, ...
            'Title', 'Parámetros', ...
            'BackgroundColor', [1 1 1]);
        parameterPanel.Layout.Row = 2;

        actionGrid = uigridlayout(tabGrid, [1 5]);
        actionGrid.Layout.Row = 3;
        actionGrid.ColumnWidth = {145, 165, 18, 100, 135};
        actionGrid.Padding = [0 0 0 0];
        actionGrid.ColumnSpacing = 8;
        runButton = uibutton(actionGrid, 'push', ...
            'Text', runLabel, ...
            'FontWeight', 'bold', ...
            'BackgroundColor', [0.05 0.39 0.62], ...
            'FontColor', [1 1 1], ...
            'ButtonPushedFcn', runCallback);
        runButton.Layout.Column = 1;
        playButton = uibutton(actionGrid, 'push', ...
            'Text', 'Reproducir ambos videos', ...
            'Enable', 'off', ...
            'ButtonPushedFcn', @(~, ~) playPreview(algorithmIndex(algorithmName)));
        playButton.Layout.Column = 2;
        playbackLamp = uilamp(actionGrid, 'Color', [0.8 0.1 0.1]);
        playbackLamp.Layout.Column = 3;
        playbackLabel = uilabel(actionGrid, 'Text', 'En pausa');
        playbackLabel.Layout.Column = 4;

        previewGrid = uigridlayout(tabGrid, [1 2]);
        previewGrid.Layout.Row = 4;
        previewGrid.ColumnWidth = {'1x', '1x'};
        previewGrid.Padding = [0 0 0 0];
        previewGrid.ColumnSpacing = 10;

        inputPanel = uipanel(previewGrid, 'Title', 'Video de entrada');
        inputPanel.Layout.Column = 1;
        outputPanel = uipanel(previewGrid, 'Title', 'Video procesado');
        outputPanel.Layout.Column = 2;
        inputAxesGrid = uigridlayout(inputPanel, [1 1]);
        inputAxesGrid.Padding = [4 4 4 4];
        outputAxesGrid = uigridlayout(outputPanel, [1 1]);

        outputAxesGrid.Padding = [4 4 4 4];
        inputAxes = uiaxes(inputAxesGrid);
        outputAxes = uiaxes(outputAxesGrid);
        outputAxes.Layout.Row = 1;
        exportButton = uibutton(actionGrid, 'push', ...
            'Text', 'Guardar video', ...
            'Enable', 'off', ...
            'ButtonPushedFcn', @(~, ~) exportProcessedVideo(algorithmIndex(algorithmName)));
        exportButton.Layout.Column = 5;
        inputAxes.XTick = [];
        inputAxes.YTick = [];
        outputAxes.XTick = [];
        outputAxes.YTick = [];
        inputAxes.Visible = 'off';
        outputAxes.Visible = 'off';

        data = struct('inputPath', '', 'outputPath', '', ...
            'resultTag', '', 'resultStem', '', 'tempFolder', '', ...
            'roiPosition', [], 'evaluation', [], ...
            'pathField', pathField, 'playButton', playButton, ...
            'parameterPanel', parameterPanel, 'inputAxes', inputAxes, ...
            'outputAxes', outputAxes, 'runButton', runButton, ...
            'exportButton', exportButton, ...
            'playbackLamp', playbackLamp, 'playbackLabel', playbackLabel, ...
            'tabGrid', tabGrid, 'actionGrid', actionGrid, 'previewGrid', previewGrid, ...
            'inputPanel', inputPanel, 'outputPanel', outputPanel);
    end

    function data = buildEvmTab(tab)
        data = buildBaseTab(tab, 'EVM', 'Ejecutar EVM', @runEvm);
        pGrid = uigridlayout(data.parameterPanel, [3 8]);
        pGrid.ColumnWidth = {105, '1x', 88, '1x', 88, '1x', 90, '1x'};
        pGrid.RowHeight = {24, 24, 24};
        pGrid.Padding = [6 4 6 4];
        pGrid.RowSpacing = 4;
        pGrid.ColumnSpacing = 5;

        data.filter = addDropDown(pGrid, 1, 2, 'Filtro', ...
            {'Ideal', 'Butterworth', 'IIR'}, 'Butterworth');
        data.alpha = addNumberField(pGrid, 1, 4, 'Alpha', 20);
        data.lambda = addNumberField(pGrid, 1, 6, 'Lambda_c', 16);
        data.chroma = addNumberField(pGrid, 1, 8, 'Croma', 0);
        data.low = addNumberField(pGrid, 2, 2, 'f_low (Hz)', 0.5);
        data.high = addNumberField(pGrid, 2, 4, 'f_high (Hz)', 2);
        data.fs = addNumberField(pGrid, 2, 6, 'F_s (Hz)', 30);
        data.r1 = addNumberField(pGrid, 2, 8, 'r1 (IIR)', 0.4);
        data.r2 = addNumberField(pGrid, 3, 2, 'r2 (IIR)', 0.05);
        data.hint = uilabel(pGrid, ...
            'Text', 'IIR: r1 debe ser mayor que r2. Ideal/Butterworth: banda y F_s.', ...
            'FontColor', [0.25 0.25 0.25]);
        data.hint.Layout.Row = 3;
        data.hint.Layout.Column = [3 8];
        data.filter.ValueChangedFcn = @updateEvmControls;
        updateEvmControls();

        function updateEvmControls(~, ~)
            isIir = strcmp(data.filter.Value, 'IIR');
            setVisible(data.low, ~isIir);
            setVisible(data.high, ~isIir);
            setVisible(data.fs, ~isIir);
            setVisible(data.r1, isIir);
            setVisible(data.r2, isIir);
        end
    end

    function data = buildPhaseTab(tab)
        data = buildBaseTab(tab, 'Phase-Based', 'Ejecutar Fase', @runPhase);
        pGrid = uigridlayout(data.parameterPanel, [3 8]);
        pGrid.ColumnWidth = {110, '1x', 92, '1x', 92, '1x', 110, '1x'};
        pGrid.RowHeight = {24, 24, 24};
        pGrid.Padding = [6 4 6 4];
        pGrid.RowSpacing = 4;
        pGrid.ColumnSpacing = 5;

        data.method = addDropDown(pGrid, 1, 2, 'Método', ...
            {'Phase-Based (original)', 'Bilateral Video Magnification Filter', ...
            'Jerk-Aware Acceleration', 'Handheld Phase (RGOMP)'}, ...
            'Phase-Based (original)');
        data.alpha = addNumberField(pGrid, 1, 4, 'Alpha', 15);
        data.low = addNumberField(pGrid, 1, 6, 'f_1 (Hz)', 0.5);
        data.high = addNumberField(pGrid, 1, 8, 'f_2 (Hz)', 2);
        data.fs = addNumberField(pGrid, 2, 2, 'F_s (Hz)', 30);
        data.filter = addDropDown(pGrid, 2, 4, 'Filtro temporal', ...
            {'FIRWindowBP', 'differenceOfButterworths', 'differenceOfIIR'}, ...
            'FIRWindowBP');
        data.pyramid = addDropDown(pGrid, 2, 6, 'Escalas/pirámide', ...
            {'octave', 'halfOctave', 'smoothHalfOctave', 'quarterOctave'}, ...
            'halfOctave');
        data.sigma = addNumberField(pGrid, 2, 8, 'Suavizado sigma', 3);
        data.methodParameterLabel = uilabel(pGrid, ...
            'Text', 'epsilon (px)', 'HorizontalAlignment', 'right');
        data.methodParameterLabel.Layout.Row = 3;
        data.methodParameterLabel.Layout.Column = 1;
        data.methodParameter = uieditfield(pGrid, 'numeric', ...
            'Value', 0.25, 'Limits', [0 Inf], ...
            'UserData', data.methodParameterLabel);
        data.methodParameter.Layout.Row = 3;
        data.methodParameter.Layout.Column = 2;
        data.maxAtoms = addNumberField(pGrid, 3, 4, 'OMP átomos', 3);
        data.roiLabel = uilabel(pGrid, ...
            'Text', 'Región:', 'HorizontalAlignment', 'right');
        data.roiLabel.Layout.Row = 3;
        data.roiLabel.Layout.Column = 5;
        data.roiButton = uibutton(pGrid, 'push', ...
            'Text', 'Seleccionar ROI...', ...
            'ButtonPushedFcn', @selectHandheldROI);
        data.roiButton.Layout.Row = 3;
        data.roiButton.Layout.Column = 6;
        data.methodHint = uilabel(pGrid, ...
            'Text', 'ε limita desplazamiento; f objetivo = (f1+f2)/2.', ...
            'FontSize', 10);
        data.methodHint.Layout.Row = 3;
        data.methodHint.Layout.Column = [7 8];
        data.method.ValueChangedFcn = @updatePhaseMethodControls;
        updatePhaseMethodControls();

        function updatePhaseMethodControls(~, ~)
            method = data.method.Value;
            isOriginal = strcmp(method, 'Phase-Based (original)');
            isBilateral = strcmp(method, 'Bilateral Video Magnification Filter');
            isJerk = strcmp(method, 'Jerk-Aware Acceleration');
            isHandheld = strcmp(method, 'Handheld Phase (RGOMP)');
            setVisible(data.filter, isOriginal);
            setVisible(data.sigma, isOriginal);
            setVisible(data.methodParameter, ~isOriginal);
            setVisible(data.maxAtoms, isHandheld);
            data.roiButton.Visible = visibilityText(isHandheld);
            data.roiLabel.Visible = visibilityText(isHandheld);
            data.methodParameterLabel.Visible = visibilityText(~isOriginal);
            data.methodHint.Visible = 'on';
            if isOriginal
                data.methodParameterLabel.Text = 'Parámetro';
                data.methodHint.Text = ...
                    'Phase-Based original usa filtro temporal y suavizado.';
                data.runButton.Text = 'Ejecutar Fase';
            elseif isBilateral
                data.methodParameterLabel.Text = 'epsilon (px)';
                data.methodParameter.Value = 0.25;
                data.methodHint.Text = ...
                    'BVMF: ε limita desplazamiento; ft=(f1+f2)/2.';
                data.runButton.Text = 'Ejecutar BVMF';
            elseif isJerk
                data.methodParameterLabel.Text = 'beta JAF';
                data.methodParameter.Value = 1;
                data.methodHint.Text = ...
                    'Jerk-aware: β controla supresión de cambios abruptos.';
                data.runButton.Text = 'Ejecutar Jerk-Aware';
            else
                data.methodParameterLabel.Text = 'eta fondo';
                data.methodParameter.Value = 0.1;
                data.methodHint.Text = ...
                    'Seleccione ROI; η conserva una fracción fuera de ella.';
                data.runButton.Text = 'Ejecutar Handheld RGOMP';
            end
        end
    end

    function data = buildRieszTab(tab)
        data = buildBaseTab(tab, 'Riesz', 'Ejecutar Riesz', @runRiesz);
        pGrid = uigridlayout(data.parameterPanel, [2 6]);
        pGrid.ColumnWidth = {110, '1x', 110, '1x', 110, '1x'};
        pGrid.RowHeight = {24, 24};
        pGrid.Padding = [6 4 6 4];
        pGrid.ColumnSpacing = 6;
        data.alpha = addNumberField(pGrid, 1, 2, 'Alpha', 10);
        data.low = addNumberField(pGrid, 1, 4, 'f_low (Hz)', 0.8);
        data.high = addNumberField(pGrid, 1, 6, 'f_high (Hz)', 1.2);
        data.fs = addNumberField(pGrid, 2, 2, 'F_s (Hz)', 30);
        data.fs.Tooltip = ...
            'Se carga el FPS del archivo. Edite F_s si conoce la tasa de captura de los fotogramas.';
    end

    function selectInputVideo(algorithmName)
        [fileName, folderName] = uigetfile( ...
            {'*.mp4;*.avi;*.mov;*.m4v', 'Videos (*.mp4, *.avi, *.mov, *.m4v)'}, ...
            ['Seleccionar video de entrada - ' algorithmName]);
        if isequal(fileName, 0)
            return;
        end
        index = algorithmIndex(algorithmName);
        clearProcessedPreview(index);
        tabData{index}.inputPath = fullfile(folderName, fileName);
        tabData{index}.pathField.Value = tabData{index}.inputPath;
        if index == 2
            tabData{index}.roiPosition = [];
            tabData{index}.methodHint.Text = ...
                'Seleccione ROI; η conserva una fracción fuera de ella.';
        end
        try
            videoFps = displayFrame(tabData{index}.inputAxes, tabData{index}.inputPath, 1);
            if index == 3
                tabData{index}.fs.Value = videoFps;
            end
        catch exception
            uialert(fig, exception.message, 'No se pudo previsualizar el video');
        end
    end

    function runEvm(~, ~)
        data = tabData{1};
        try
            validateVideo(data.inputPath);
            alpha = fieldValue(data.alpha, 'Alpha');
            lambda = fieldValue(data.lambda, 'Lambda_c');
            chroma = fieldValue(data.chroma, 'Croma');
            if alpha < 0 || lambda <= 0
                error('GUI:InvalidEVMParameters', ...
                    'Alpha debe ser no negativo y Lambda_c debe ser mayor que cero.');
            end
            filterName = data.filter.Value;

            if strcmp(filterName, 'IIR')
                r1 = fieldValue(data.r1, 'r1');
                r2 = fieldValue(data.r2, 'r2');
                if ~(r1 > r2 && r2 > 0 && r1 < 1)
                    error('GUI:InvalidIIR', 'Para IIR se requiere 0 < r2 < r1 < 1.');
                end
            else
                fs = fieldValue(data.fs, 'F_s');
                lowHz = fieldValue(data.low, 'f_low');
                highHz = fieldValue(data.high, 'f_high');
                if ~(lowHz > 0 && highHz > lowHz && highHz < fs/2)
                    error('GUI:InvalidBand', ...
                        'Requiere 0 < f_low < f_high < F_s/2 (límite de Nyquist).');
                end
            end

            tag = resultTag(data, 'EVM');
            [~, stem] = fileparts(data.inputPath);
            clearProcessedPreview(1);
            tempFolder = createTemporaryOutputFolder(previewRoot);
            outputPath = fullfile(tempFolder, 'preview.avi');
            progress = uiprogressdlg(fig, ...
                'Title', 'Procesando EVM', ...
                'Message', '0% - Iniciando procesamiento', ...
                'Value', 0, 'Cancelable', 'off');
            drawnow;
            beginProcessingEvaluation(1, ['EVM/' filterName], ...
                data.inputPath, parameterSummary(1, data));
            try
                switch filterName
                    case 'Ideal'
                        amplify_spatial_lpyr_temporal_ideal( ...
                            data.inputPath, tempFolder, alpha, lambda, ...
                            lowHz, highHz, fs, chroma, ...
                            @(fraction, message) reportProcessingProgress( ...
                            1, progress, fraction, message));
                        generatedName = [stem '-ideal-from-' num2str(lowHz) ...
                            '-to-' num2str(highHz) '-alpha-' num2str(alpha) ...
                            '-lambda_c-' num2str(lambda) '-chromAtn-' ...
                            num2str(chroma) '.avi'];
                    case 'Butterworth'
                        amplify_spatial_lpyr_temporal_butter( ...
                            data.inputPath, tempFolder, alpha, lambda, ...
                            lowHz, highHz, fs, chroma, ...
                            @(fraction, message) reportProcessingProgress( ...
                            1, progress, fraction, message));
                        generatedName = [stem '-butter-from-' num2str(lowHz) ...
                            '-to-' num2str(highHz) '-alpha-' num2str(alpha) ...
                            '-lambda_c-' num2str(lambda) '-chromAtn-' ...
                            num2str(chroma) '.avi'];
                    case 'IIR'
                        amplify_spatial_lpyr_temporal_iir( ...
                            data.inputPath, tempFolder, alpha, lambda, ...
                            r1, r2, chroma, ...
                            @(fraction, message) reportProcessingProgress( ...
                            1, progress, fraction, message));
                        generatedName = [stem '-iir-r1-' num2str(r1) ...
                            '-r2-' num2str(r2) '-alpha-' num2str(alpha) ...
                            '-lambda_c-' num2str(lambda) '-chromAtn-' ...
                            num2str(chroma) '.avi'];
                end
                generatedPath = fullfile(tempFolder, generatedName);
                moveProcessedFile(generatedPath, outputPath);
                completeProcessingEvaluation(1, outputPath);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(1, data.inputPath, outputPath, tempFolder, stem, tag);
            uialert(fig, 'Vista previa lista. Pulse Guardar video para conservar el resultado.', ...
                'EVM finalizado', 'Icon', 'success');
        catch exception
            reportFailure('Error al ejecutar EVM', exception);
        end
    end

    function selectHandheldROI(~, ~)
        data = tabData{2};
        try
            validateVideo(data.inputPath);
            reader = VideoReader(data.inputPath);
            maxDisplayWidth = 900;
            resizeFactor = min(1, maxDisplayWidth/reader.Width);
            displayHeight = max(1, round(reader.Height*resizeFactor));
            displayWidth = max(1, round(reader.Width*resizeFactor));
            meanFrame = zeros(displayHeight, displayWidth, 3, 'single');
            frameCount = 0;
            while hasFrame(reader)
                frame = im2single(readFrame(reader));
                if size(frame, 3) == 1
                    frame = repmat(frame, 1, 1, 3);
                end
                frame = imresize(frame, [displayHeight displayWidth]);
                meanFrame = meanFrame + frame;
                frameCount = frameCount+1;
            end
            if frameCount == 0
                error('GUI:EmptyROIFrame', 'No se pudieron leer fotogramas.');
            end
            meanFrame = meanFrame ./ frameCount;
            roiFigure = figure('Name', 'Seleccione la ROI del objeto', ...
                'NumberTitle', 'off', 'Color', 'white');
            roiCleanup = onCleanup(@() closeIfValid(roiFigure)); %#ok<NASGU>
            roiAxes = axes(roiFigure);
            imshow(meanFrame, 'Parent', roiAxes);
            title(roiAxes, ...
                'Dibuje un rectangulo alrededor del objeto de interes y confirme');
            roi = drawrectangle(roiAxes, 'Color', 'r');
            wait(roi);
            if ~isvalid(roi)
                return;
            end
            displayPosition = roi.Position;
            if numel(displayPosition) ~= 4 || any(displayPosition(3:4) <= 0)
                error('GUI:InvalidROI', 'La ROI debe tener area positiva.');
            end
            scaleX = reader.Width/displayWidth;
            scaleY = reader.Height/displayHeight;
            data.roiPosition = [displayPosition(1)*scaleX, ...
                displayPosition(2)*scaleY, displayPosition(3)*scaleX, ...
                displayPosition(4)*scaleY];
            tabData{2} = data;
            data.methodHint.Text = sprintf('ROI: [%.0f %.0f %.0f %.0f] px', ...
                data.roiPosition);
        catch exception
            reportFailure('No se pudo seleccionar la ROI', exception);
        end
    end

    function runPhase(~, ~)
        data = tabData{2};
        try
            validateVideo(data.inputPath);
            alpha = fieldValue(data.alpha, 'Alpha');
            lowHz = fieldValue(data.low, 'f_1');
            highHz = fieldValue(data.high, 'f_2');
            fs = fieldValue(data.fs, 'F_s');
            if alpha < 0
                error('GUI:InvalidAlpha', 'Alpha debe ser mayor o igual que cero.');
            end
            validateBand(lowHz, highHz, fs);
            method = data.method.Value;
            if strcmp(method, 'Handheld Phase (RGOMP)') && isempty(data.roiPosition)
                selectHandheldROI([], []);
                data = tabData{2};
                if isempty(data.roiPosition)
                    error('GUI:MissingROI', ...
                        'Seleccione una ROI para ejecutar el método handheld.');
                end
            end

            if strcmp(method, 'Phase-Based (original)')
                sigma = fieldValue(data.sigma, 'Sigma');
                if sigma < 0
                    error('GUI:InvalidSigma', ...
                        'Sigma debe ser mayor o igual que cero.');
                end
                tag = resultTag(data, 'PVM');
            else
                methodValue = fieldValue(data.methodParameter, 'Parámetro del método');
                switch method
                    case 'Bilateral Video Magnification Filter'
                        if methodValue <= 0
                            error('GUI:InvalidEpsilon', ...
                                'epsilonPixels debe ser mayor que cero.');
                        end
                        tag = sprintf('BVMF_alpha%s_ft%s_eps%s', ...
                            num2str(alpha, 8), num2str((lowHz+highHz)/2, 8), ...
                            num2str(methodValue, 8));
                    case 'Jerk-Aware Acceleration'
                        if methodValue <= 0
                            error('GUI:InvalidBeta', 'beta debe ser mayor que cero.');
                        end
                        tag = sprintf('JerkAware_alpha%s_ft%s_beta%s', ...
                            num2str(alpha, 8), num2str((lowHz+highHz)/2, 8), ...
                            num2str(methodValue, 8));
                    case 'Handheld Phase (RGOMP)'
                        if methodValue < 0 || methodValue > 1
                            error('GUI:InvalidEta', ...
                                'La retención eta debe estar entre cero y uno.');
                        end
                        maxAtoms = fieldValue(data.maxAtoms, 'OMP átomos');
                        if maxAtoms < 1 || maxAtoms ~= fix(maxAtoms)
                            error('GUI:InvalidAtoms', ...
                                'OMP átomos debe ser un entero positivo.');
                        end
                        tag = sprintf('HandheldRGOMP_alpha%s_band%s-%s_eta%s_atoms%d', ...
                            num2str(alpha, 8), num2str(lowHz, 8), ...
                            num2str(highHz, 8), num2str(methodValue, 8), maxAtoms);
                    otherwise
                        error('GUI:UnknownPhaseMethod', ...
                            'Método Phase no reconocido: %s', method);
                end
            end

            [~, stem] = fileparts(data.inputPath);
            clearProcessedPreview(2);
            tempFolder = createTemporaryOutputFolder(previewRoot);
            outputPath = fullfile(tempFolder, 'preview.avi');
            progress = uiprogressdlg(fig, ...
                'Title', 'Procesando Phase-Based EVM', ...
                'Message', '0% - Preparando procesamiento', ...
                'Value', 0, 'Cancelable', 'off');
            drawnow;
            beginProcessingEvaluation(2, method, data.inputPath, ...
                parameterSummary(2, data));
            try
                progressFcn = @(fraction, message) ...
                    reportProcessingProgress(2, progress, fraction, message);
                switch method
                    case 'Phase-Based (original)'
                        filterFunction = str2func(data.filter.Value);
                        generatedName = phaseAmplify(data.inputPath, alpha, ...
                            lowHz, highHz, fs, tempFolder, ...
                            'sigma', sigma, ...
                            'pyrType', data.pyramid.Value, ...
                            'temporalFilter', filterFunction, ...
                            'progressFcn', progressFcn);
                        generatedPath = fullfile(tempFolder, generatedName);
                        moveProcessedFile(generatedPath, outputPath);
                    case 'Bilateral Video Magnification Filter'
                        bilateralVideoMagnification(data.inputPath, outputPath, ...
                            alpha, (lowHz+highHz)/2, fs, methodValue, ...
                            'PyramidType', data.pyramid.Value, ...
                            'ProgressFcn', progressFcn);
                    case 'Jerk-Aware Acceleration'
                        jerkAwareVideoAccelerationMagnification( ...
                            data.inputPath, outputPath, alpha, ...
                            (lowHz+highHz)/2, fs, methodValue, ...
                            'PyramidType', data.pyramid.Value, ...
                            'ProgressFcn', progressFcn);
                    case 'Handheld Phase (RGOMP)'
                        handheldPhaseMagnification(data.inputPath, outputPath, ...
                            alpha, lowHz, highHz, fs, data.roiPosition, ...
                            'PyramidType', data.pyramid.Value, ...
                            'Beta', 1, ...
                            'BackgroundRetention', methodValue, ...
                            'MaxAtoms', maxAtoms, ...
                            'ProgressFcn', progressFcn);
                end
                completeProcessingEvaluation(2, outputPath);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(2, data.inputPath, outputPath, tempFolder, stem, tag);
            uialert(fig, 'Vista previa lista. Pulse Guardar video para conservar el resultado.', ...
                'Phase-Based finalizado', 'Icon', 'success');
        catch exception
            reportFailure('Error al ejecutar Phase-Based EVM', exception);
        end
    end

    function runRiesz(~, ~)
        data = tabData{3};
        try
            validateVideo(data.inputPath);
            alpha = fieldValue(data.alpha, 'Alpha');
            lowHz = fieldValue(data.low, 'f_low');
            highHz = fieldValue(data.high, 'f_high');
            fs = fieldValue(data.fs, 'F_s');
            if alpha < 0
                error('GUI:InvalidAlpha', 'Alpha debe ser mayor o igual que cero.');
            end
            if fs <= 0
                error('GUI:InvalidSamplingRate', 'F_s debe ser mayor que cero.');
            end
            if ~(lowHz > 0 && highHz > lowHz && highHz < fs/2)
                error('GUI:InvalidBand', ...
                    'Requiere 0 < f_low < f_high < F_s/2. Con F_s = %g Hz, f_high debe ser menor que %g Hz.', ...
                    fs, fs/2);
            end

            tag = resultTag(data, 'Riesz');
            [~, stem] = fileparts(data.inputPath);
            clearProcessedPreview(3);
            tempFolder = createTemporaryOutputFolder(previewRoot);
            outputPath = fullfile(tempFolder, 'preview.avi');
            tempOutput = fullfile(tempFolder, 'riesz_output.avi');
            progress = uiprogressdlg(fig, ...
                'Title', 'Procesando Riesz Pyramid', ...
                'Message', '0% - Preparando procesamiento', ...
                'Value', 0, 'Cancelable', 'off');
            drawnow;
            beginProcessingEvaluation(3, 'Riesz Pyramid', ...
                data.inputPath, parameterSummary(3, data));
            try
                rieszMagnifyVideo(data.inputPath, tempOutput, alpha, ...
                    lowHz, highHz, 'SamplingRate', fs, 'Overwrite', true, 'Verbose', false, ...
                    'ProgressFcn', ...
                    @(fraction, message) reportProcessingProgress( ...
                    3, progress, fraction, message));
                moveProcessedFile(tempOutput, outputPath);
                completeProcessingEvaluation(3, outputPath);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(3, data.inputPath, outputPath, tempFolder, stem, tag);
            uialert(fig, 'Vista previa lista. Pulse Guardar video para conservar el resultado.', ...
                'Riesz finalizado', 'Icon', 'success');
        catch exception
            reportFailure('Error al ejecutar Riesz Pyramid', exception);
        end
    end

    function exportProcessedVideo(index)
        data = tabData{index};
        videoSaved = false;
        csvSaved = false;
        try
            if isempty(data.outputPath) || ~isfile(data.outputPath)
                error('GUI:MissingOutput', 'Primero genere un video procesado.');
            end
            if isempty(data.evaluation) || data.evaluation.logged
                error('GUI:MissingEvaluation', ...
                    'Este procesamiento no tiene datos pendientes o ya fue registrado.');
            end
            videoType = uiconfirm(fig, ...
                'Indique si la secuencia de entrada es sintética o real.', ...
                'Tipo de secuencia', ...
                'Options', {'Sintética', 'Real', 'Cancelar'}, ...
                'DefaultOption', 'Cancelar', 'CancelOption', 'Cancelar');
            if isempty(videoType) || strcmp(videoType, 'Cancelar')
                return;
            end
            referencePath = '';
            if strcmp(videoType, 'Sintética')
                referenceChoice = uiconfirm(fig, ...
                    ['¿Hay un video ideal de magnificación para comparar? ' ...
                    'Sin referencia, las métricas de calidad quedarán como NaN.'], ...
                    'Referencia ideal', ...
                    'Options', {'Seleccionar referencia', ...
                    'Guardar sin referencia', 'Cancelar guardado'}, ...
                    'DefaultOption', 'Guardar sin referencia', ...
                    'CancelOption', 'Cancelar guardado');
                if strcmp(referenceChoice, 'Cancelar guardado') || ...
                        isempty(referenceChoice)
                    return;
                elseif strcmp(referenceChoice, 'Seleccionar referencia')
                    [referenceName, referenceFolder] = uigetfile( ...
                        {'*.mp4;*.avi;*.mov;*.m4v', ...
                        'Videos (*.mp4, *.avi, *.mov, *.m4v)'}, ...
                        'Seleccionar video ideal de magnificación');
                    if isequal(referenceName, 0)
                        return;
                    end
                    referencePath = fullfile(referenceFolder, referenceName);
                end
            end
            data.evaluation = evaluateAgainstReference( ...
                data.evaluation, data.outputPath, referencePath);
            tabData{index} = data;

            folders = {'EVM_results', 'Phase_results', 'Riesz_results'};
            resultsFolder = fullfile(resultsRoot, folders{index});
            ensureResultsFolder(resultsFolder);
            destino = uniqueOutputPath(resultsFolder, data.resultStem, data.resultTag);
            data.exportButton.Enable = 'off';
            restoreButton = onCleanup(@() restoreExportButton(index)); %#ok<NASGU>
            progress = uiprogressdlg(fig, 'Title', 'Guardando video', ...
                'Message', 'Agregando etiqueta de parametros...', 'Value', 0);
            closeProgress = onCleanup(@() close(progress)); %#ok<NASGU>
            stagedPath = fullfile(data.tempFolder, 'export.avi');
            label = strrep(data.resultTag, '_', ' | ');
            writeLabeledVideo(data.outputPath, stagedPath, label, ...
                @(fraction, message) updateProgress(progress, fraction, message));
            moveProcessedFile(stagedPath, destino);
            videoSaved = true;

            csvPath = appendEvaluationRecord(index, videoType);
            csvSaved = true;
            data = tabData{index};
            data.evaluation.logged = true;
            data.evaluation.videoType = videoType;
            data.evaluation.savedVideoPath = destino;
            tabData{index} = data;

            askToExportEvaluationExcel(csvPath);
            uialert(fig, ...
                ['Video y evaluación guardados:' newline destino newline ...
                'CSV acumulado:' newline csvPath], ...
                'Exportación completada', 'Icon', 'success');
        catch exception
            if videoSaved && csvSaved
                failureTitle = ...
                    'Video y CSV guardados; falló la exportación Excel';
            elseif videoSaved
                failureTitle = ...
                    'Video guardado, pero falló el registro en el CSV';
            else
                failureTitle = 'Error al exportar el video';
            end
            reportFailure(failureTitle, exception);
        end
    end

    function tag = resultTag(data, algorithm)
        tag = [algorithm '_alpha' num2str(data.alpha.Value, 12)];
        if strcmp(algorithm, 'EVM') && strcmp(data.filter.Value, 'IIR')
            reader = VideoReader(data.inputPath);
            tag = [tag '_r1' num2str(data.r1.Value, 12) ...
                '_r2' num2str(data.r2.Value, 12) '_fs' num2str(reader.FrameRate, 12)];
        else
            tag = [tag '_flow' num2str(data.low.Value, 12) ...
                '_fhigh' num2str(data.high.Value, 12) '_fs' num2str(data.fs.Value, 12)];
        end
        if isfield(data, 'filter'), tag = [tag '_filter' data.filter.Value]; end
        if strcmp(algorithm, 'EVM')
            tag = [tag '_lambda' num2str(data.lambda.Value, 12) ...
                '_chroma' num2str(data.chroma.Value, 12)];
        elseif strcmp(algorithm, 'PVM')
            tag = [tag '_pyr' data.pyramid.Value '_sigma' num2str(data.sigma.Value, 12) '_ori4'];
        elseif strcmp(algorithm, 'Riesz')
            tag = [tag '_filterButterworth_order1_sigma2_levelsAll'];
        end
    end

    function preparePreview(index, inputPath, outputPath, tempFolder, stem, tag)
        stopPreview(index);
        data = tabData{index};
        data.outputPath = outputPath;
        data.tempFolder = tempFolder;
        data.resultStem = stem;
        data.resultTag = tag;
        data.playButton.Enable = 'on';
        data.exportButton.Enable = 'on';
        tabData{index} = data;
        displayFrame(data.inputAxes, inputPath, 1);
        displayFrame(data.outputAxes, outputPath, 1);
    end

    function clearProcessedPreview(index)
        stopPreview(index);
        data = tabData{index};
        if ~isempty(data.tempFolder)
            removeTemporaryOutputFolder(data.tempFolder);
        end
        data.tempFolder = '';
        data.resultStem = '';
        data.resultTag = '';
        data.outputPath = '';
        data.evaluation = [];
        data.playButton.Enable = 'off';
        data.exportButton.Enable = 'off';
        cla(data.outputAxes);
        data.outputAxes.Visible = 'off';
        tabData{index} = data;
    end

    function setPlaybackStatus(index, playing)
        if isempty(tabData{index}), return; end
        data = tabData{index};
        if playing
            data.playbackLamp.Color = [0.1 0.75 0.2];
            data.playbackLabel.Text = 'Reproduciendo';
            data.playButton.Text = 'Pausar ambos videos';
        else
            data.playbackLamp.Color = [0.8 0.1 0.1];
            data.playbackLabel.Text = 'En pausa';
            data.playButton.Text = 'Reproducir ambos videos';
        end
    end

    function playPreview(index)
        activeTimer = previewTimers{index};
        if ~isempty(activeTimer) && isvalid(activeTimer)
            if strcmp(activeTimer.Running, 'on')
                stop(activeTimer);
                setPlaybackStatus(index, false);
            else
                for j = 1:numel(previewTimers)
                    if j ~= index, stopPreview(j); end
                end
                start(activeTimer);
                setPlaybackStatus(index, true);
            end
            return;
        end
        data = tabData{index};
        if isempty(data.outputPath) || ~isfile(data.outputPath)
            uialert(fig, 'Primero procese un video para habilitar la reproducción.', ...
                'Video procesado no disponible');
            return;
        end
        stopPreview(index);
        for otherIndex = 1:numel(previewTimers)
            if otherIndex ~= index
                stopPreview(otherIndex);
            end
        end
        inputPath = data.inputPath;
        outputPath = data.outputPath;
        state = struct( ...
            'inputReader', VideoReader(inputPath), ...
            'outputReader', VideoReader(outputPath), ...
            'inputPath', inputPath, ...
            'outputPath', outputPath);
        previewStates{index} = state;
        axesIn = tabData{index}.inputAxes;
        axesOut = tabData{index}.outputAxes;
        axesIn.Visible = 'on';
        axesOut.Visible = 'on';
        try
            cla(axesIn);
            cla(axesOut);
            state.inputImage = image(axesIn, readFrame(state.inputReader));
            state.outputImage = image(axesOut, readFrame(state.outputReader));
            axis(axesIn, 'image');
            axis(axesOut, 'image');
        catch exception
            stopPreview(index);
            rethrow(exception);
        end
        previewStates{index} = state;
        frameRate = min(state.inputReader.FrameRate, state.outputReader.FrameRate);
        playbackTimer = timer( ...
            'ExecutionMode', 'fixedRate', ...
            'BusyMode', 'drop', ...
            'Period', max(0.03, 1/frameRate), ...
            'TimerFcn', @(~, ~) tickPreview(index));
        previewTimers{index} = playbackTimer;
        start(playbackTimer);
        setPlaybackStatus(index, true);
    end

    function tickPreview(index)
        if isempty(previewStates{index})
            return;
        end
        state = previewStates{index};
        if ~hasFrame(state.inputReader) || ~hasFrame(state.outputReader)
            state.inputReader = VideoReader(state.inputPath);
            state.outputReader = VideoReader(state.outputPath);
        end
        if hasFrame(state.inputReader)
            frameIn = readFrame(state.inputReader);
            set(state.inputImage, 'CData', frameIn);
        end
        if hasFrame(state.outputReader)
            frameOut = readFrame(state.outputReader);
            set(state.outputImage, 'CData', frameOut);
        end
        previewStates{index} = state;
        drawnow limitrate;
    end

    function stopPreview(index)
        playbackTimer = previewTimers{index};
        if ~isempty(playbackTimer) && isvalid(playbackTimer)
            stop(playbackTimer);
            delete(playbackTimer);
        end
        previewTimers{index} = [];
        previewStates{index} = [];
        setPlaybackStatus(index, false);
    end

    function videoFps = displayFrame(ax, videoPath, frameIndex)
        reader = VideoReader(videoPath);
        videoFps = reader.FrameRate;
        frame = read(reader, frameIndex);
        cla(ax);
        image(ax, frame);
        axis(ax, 'image');
        ax.Visible = 'on';
        ax.XTick = [];
        ax.YTick = [];
    end

    function closeApplication(~, ~)
        for timerIndex = 1:numel(previewTimers)
            stopPreview(timerIndex);
        end
        delete(fig);
    end

    function reportFailure(titleText, exception)
        details = getReport(exception, 'basic', 'hyperlinks', 'off');
        fprintf(2, '%s\n%s\n', titleText, details);
        if isvalid(fig)
            uialert(fig, details, titleText, 'Icon', 'error');
        end
    end

    function updateProgress(progress, fraction, message)
        if isvalid(progress)
            percent = round(100*min(1, max(0, fraction)));
            currentPercent = round(100*progress.Value);
            if percent ~= currentPercent || percent == 100
                progress.Value = percent/100;
                progress.Message = sprintf('%d%% - %s', percent, message);
                drawnow limitrate nocallbacks;
            end
        end
    end

    function beginProcessingEvaluation(index, algorithm, inputPath, parameters)
        data = tabData{index};
        resourceStart = currentProcessResources();
        uuid = javaMethod('randomUUID', 'java.util.UUID');
        experimentId = char(uuid.toString());
        evaluation = struct( ...
            'id', experimentId, ...
            'algorithm', algorithm, ...
            'inputPath', inputPath, ...
            'parameters', parameters, ...
            'timerToken', tic, ...
            'ramStartMB', resourceStart.ramMB, ...
            'ramPeakMB', resourceStart.ramMB, ...
            'cpuStartSeconds', resourceStart.cpuSeconds, ...
            'processorCount', resourceStart.processorCount, ...
            'lastResourceSampleSeconds', 0, ...
            'ramMaxMB', NaN, ...
            'ramIncrementalMB', NaN, ...
            'cpuAveragePercent', NaN, ...
            'processingSeconds', NaN, ...
            'fpsProcessing', NaN, ...
            'frameCount', NaN, ...
            'inputFrameCount', NaN, ...
            'durationSeconds', NaN, ...
            'fpsInput', NaN, ...
            'resolution', '', ...
            'snrDB', NaN, ...
            'ssim', NaN, ...
            'rmse', NaN, ...
            'errorAmplitudePercent', NaN, ...
            'errorFrequencyHz', NaN, ...
            'referencePath', '', ...
            'processingRatio', NaN, ...
            'maxFrameDelaySeconds', NaN, ...
            'operationalClass', '', ...
            'observations', '', ...
            'logged', false);
        data.evaluation = evaluation;
        tabData{index} = data;
    end

    function reportProcessingProgress(index, progress, fraction, message)
        sampleProcessingResources(index);
        updateProgress(progress, fraction, message);
    end

    function sampleProcessingResources(index, forceSample)
        if nargin < 2
            forceSample = false;
        end
        data = tabData{index};
        if isempty(data.evaluation)
            return;
        end
        elapsed = toc(data.evaluation.timerToken);
        if ~forceSample && ...
                elapsed-data.evaluation.lastResourceSampleSeconds < 0.25
            return;
        end
        resources = currentProcessResources();
        if isfinite(resources.ramMB)
            if ~isfinite(data.evaluation.ramPeakMB)
                data.evaluation.ramPeakMB = resources.ramMB;
            else
                data.evaluation.ramPeakMB = max( ...
                    data.evaluation.ramPeakMB, resources.ramMB);
            end
        end
        data.evaluation.lastResourceSampleSeconds = elapsed;
        tabData{index} = data;
    end

    function completeProcessingEvaluation(index, outputPath)
        sampleProcessingResources(index, true);
        data = tabData{index};
        evaluation = data.evaluation;
        resourcesEnd = currentProcessResources();
        evaluation.processingSeconds = toc(evaluation.timerToken);
        if isfinite(resourcesEnd.ramMB)
            if ~isfinite(evaluation.ramPeakMB)
                evaluation.ramPeakMB = resourcesEnd.ramMB;
            else
                evaluation.ramPeakMB = max( ...
                    evaluation.ramPeakMB, resourcesEnd.ramMB);
            end
        end
        evaluation.ramMaxMB = evaluation.ramPeakMB;
        if isfinite(evaluation.ramMaxMB) && isfinite(evaluation.ramStartMB)
            evaluation.ramIncrementalMB = ...
                evaluation.ramMaxMB - evaluation.ramStartMB;
        end
        if isfinite(evaluation.cpuStartSeconds) && ...
                isfinite(resourcesEnd.cpuSeconds) && ...
                isfinite(evaluation.processorCount) && ...
                evaluation.processorCount > 0 && evaluation.processingSeconds > 0
            cpuSeconds = resourcesEnd.cpuSeconds - evaluation.cpuStartSeconds;
            if cpuSeconds >= 0
                evaluation.cpuAveragePercent = ...
                    100*cpuSeconds / ...
                    (evaluation.processingSeconds*evaluation.processorCount);
            end
        end

        quality = measureVideoMetadata(evaluation.inputPath, outputPath);
        evaluation.frameCount = quality.outputFrameCount;
        evaluation.inputFrameCount = quality.inputFrameCount;
        evaluation.durationSeconds = quality.durationSeconds;
        evaluation.fpsInput = quality.fpsInput;
        evaluation.resolution = quality.resolution;
        if evaluation.processingSeconds > 0 && ...
                isfinite(evaluation.frameCount)
            evaluation.fpsProcessing = ...
                evaluation.frameCount/evaluation.processingSeconds;
        end
        notes = quality.observations;
        if ~isfinite(evaluation.ramMaxMB)
            notes{end+1} = 'RAM no disponible mediante la API de proceso del sistema.';
        end
        if ~isfinite(evaluation.cpuAveragePercent)
            notes{end+1} = 'CPU no disponible mediante la API de proceso del sistema.';
        end
        notes{end+1} = ...
            'Sin referencia ideal, SNR, SSIM, RMSE de movimiento y errores de amplitud/frecuencia quedan como NaN.';
        notes{end+1} = ...
            'RAM máxima es el máximo observado por muestreo cada 0.25 s en callbacks y en los límites del procesamiento.';
        notes{end+1} = ...
            sprintf('Clasificación: Offline si T_proceso/T_video > %.2f; para tiempo real se exige además presupuesto y retardo máximo por cuadro verificados.', ...
            quasiRealtimeFactor);
        notes{end+1} = ...
            'Retardo máximo por cuadro no medido: los procesadores por lotes no exponen una latencia individual verificable.';
        if isfinite(evaluation.frameCount) && ...
                isfinite(evaluation.inputFrameCount) && ...
                evaluation.frameCount ~= evaluation.inputFrameCount
            notes{end+1} = ...
                'El número de cuadros de salida no coincide con la entrada.';
        end
        if isfinite(evaluation.durationSeconds) && evaluation.durationSeconds > 0
            evaluation.processingRatio = ...
                evaluation.processingSeconds/evaluation.durationSeconds;
            if evaluation.processingRatio > quasiRealtimeFactor
                evaluation.operationalClass = 'Offline';
            elseif isRealTimeVerified(evaluation)
                evaluation.operationalClass = 'Tiempo real';
            elseif isfinite(evaluation.frameCount) && ...
                    isfinite(evaluation.inputFrameCount) && ...
                    isfinite(evaluation.fpsProcessing) && ...
                    isfinite(evaluation.fpsInput)
                evaluation.operationalClass = 'Cuasi-tiempo real';
                notes{end+1} = ...
                    'No se afirma tiempo real: los algoritmos por lotes no reportan latencia individual por cuadro.';
            else
                evaluation.operationalClass = 'No verificable';
                notes{end+1} = ...
                    'No se pudo determinar la clasificación: faltan metadatos de cuadros o FPS.';
            end
        else
            evaluation.operationalClass = 'No verificable';
            notes{end+1} = ...
                'No se pudo determinar la clasificación: duración del video no disponible.';
        end
        evaluation.observations = strjoin(notes, ' ');
        data.evaluation = evaluation;
        tabData{index} = data;
    end

    function resources = currentProcessResources()
        resources = struct('ramMB', NaN, 'cpuSeconds', NaN, ...
            'processorCount', NaN);
        try
            process = System.Diagnostics.Process.GetCurrentProcess();
            resources.ramMB = double(process.WorkingSet64)/(1024^2);
            resources.cpuSeconds = ...
                double(process.TotalProcessorTime.TotalSeconds);
            resources.processorCount = ...
                double(System.Environment.ProcessorCount);
        catch
            % Unsupported system APIs leave these metrics explicitly unavailable.
        end
    end

    function quality = measureVideoMetadata(inputPath, outputPath)
        quality = struct( ...
            'outputFrameCount', NaN, ...
            'inputFrameCount', NaN, ...
            'durationSeconds', NaN, ...
            'fpsInput', NaN, ...
            'resolution', '', ...
            'observations', {{}});
        try
            inputReader = VideoReader(inputPath);
            outputReader = VideoReader(outputPath);
            quality.durationSeconds = inputReader.Duration;
            quality.fpsInput = inputReader.FrameRate;
            quality.resolution = sprintf('%dx%d', ...
                inputReader.Width, inputReader.Height);
            inputCount = 0;
            outputCount = 0;
            while hasFrame(inputReader)
                readFrame(inputReader);
                inputCount = inputCount+1;
            end
            while hasFrame(outputReader)
                readFrame(outputReader);
                outputCount = outputCount+1;
            end
            quality.inputFrameCount = inputCount;
            quality.outputFrameCount = outputCount;
        catch exception
            quality.observations{end+1} = ...
                ['No se pudieron leer metadatos del video: ' exception.message];
        end
    end

    function evaluation = evaluateAgainstReference( ...
            evaluation, processedPath, referencePath)
        evaluation.snrDB = NaN;
        evaluation.ssim = NaN;
        evaluation.rmse = NaN;
        evaluation.errorAmplitudePercent = NaN;
        evaluation.errorFrequencyHz = NaN;
        evaluation.referencePath = referencePath;

        if isempty(referencePath)
            evaluation.observations = [evaluation.observations ' ' ...
                'No se seleccionó referencia ideal; las métricas de magnificación quedan como NaN.'];
            return;
        end

        parameterValues = jsondecode(evaluation.parameters);
        parameterValues.ReferenciaIdeal = referencePath;
        evaluation.parameters = jsonencode(parameterValues);
        metrics = compareMotionWithReference(processedPath, referencePath);
        evaluation.snrDB = metrics.snrDB;
        evaluation.ssim = metrics.ssim;
        evaluation.rmse = metrics.rmse;
        evaluation.errorAmplitudePercent = metrics.errorAmplitudePercent;
        evaluation.errorFrequencyHz = metrics.errorFrequencyHz;
        evaluation.observations = [evaluation.observations ' ' ...
            strjoin(metrics.observations, ' ')];
    end

    function metrics = compareMotionWithReference(processedPath, referencePath)
        metrics = struct('snrDB', NaN, 'ssim', NaN, 'rmse', NaN, ...
            'errorAmplitudePercent', NaN, 'errorFrequencyHz', NaN, ...
            'observations', {{}});
        try
            processedReader = VideoReader(processedPath);
            referenceReader = VideoReader(referencePath);
            if processedReader.Width ~= referenceReader.Width || ...
                    processedReader.Height ~= referenceReader.Height
                metrics.observations{end+1} = ...
                    'Referencia omitida: la resolución no coincide con la salida.';
                return;
            end
            if abs(processedReader.FrameRate-referenceReader.FrameRate) > 1e-3
                metrics.observations{end+1} = ...
                    'Referencia omitida: el FPS no coincide con la salida.';
                return;
            end

            outputMotion = zeros(0, 1);
            referenceMotion = zeros(0, 1);
            previousOutput = [];
            previousReference = [];
            ssimTotal = 0;
            ssimCount = 0;
            ssimAvailable = exist('ssim', 'file') == 2;
            frameCount = 0;
            dimensionsMatch = true;
            while hasFrame(processedReader) && hasFrame(referenceReader)
                outputFrame = toGraySingle(readFrame(processedReader));
                referenceFrame = toGraySingle(readFrame(referenceReader));
                frameCount = frameCount+1;
                if ~isequal(size(outputFrame), size(referenceFrame))
                    dimensionsMatch = false;
                    continue;
                end
                if frameCount == 1
                    outputMotion(frameCount, 1) = 0;
                    referenceMotion(frameCount, 1) = 0;
                else
                    outputDifference = double(outputFrame)-double(previousOutput);
                    referenceDifference = ...
                        double(referenceFrame)-double(previousReference);
                    outputMotion(frameCount, 1) = ...
                        sqrt(mean(outputDifference(:).^2));
                    referenceMotion(frameCount, 1) = ...
                        sqrt(mean(referenceDifference(:).^2));
                end
                previousOutput = outputFrame;
                previousReference = referenceFrame;
                if ssimAvailable
                    try
                        ssimTotal = ssimTotal+ssim(outputFrame, referenceFrame);
                        ssimCount = ssimCount+1;
                    catch exception
                        ssimAvailable = false;
                        metrics.observations{end+1} = ...
                            ['SSIM no disponible: ' exception.message];
                    end
                end
            end

            if hasFrame(processedReader) || hasFrame(referenceReader)
                metrics.observations{end+1} = ...
                    'Referencia omitida: la cantidad de cuadros no coincide.';
                return;
            end
            if ~dimensionsMatch || frameCount == 0
                metrics.observations{end+1} = ...
                    'Referencia omitida: hay cuadros incompatibles o no legibles.';
                return;
            end

            outputMotion = outputMotion-mean(outputMotion);
            referenceMotion = referenceMotion-mean(referenceMotion);
            signalError = outputMotion-referenceMotion;
            metrics.rmse = sqrt(mean(signalError.^2));
            referencePower = sum(referenceMotion.^2);
            errorPower = sum(signalError.^2);
            if referencePower > 0 && errorPower > 0
                metrics.snrDB = 10*log10(referencePower/errorPower);
            elseif referencePower > 0 && errorPower == 0
                metrics.snrDB = Inf;
            end

            if ssimAvailable && ssimCount == frameCount && ssimCount > 0
                metrics.ssim = ssimTotal/ssimCount;
            elseif ~ssimAvailable && isempty(metrics.observations)
                metrics.observations{end+1} = ...
                    'SSIM no calculado: la función ssim no está disponible.';
            end

            frameRate = processedReader.FrameRate;
            [outputAmplitude, outputFrequency] = ...
                motionSignalFeatures(outputMotion, frameRate);
            [referenceAmplitude, referenceFrequency] = ...
                motionSignalFeatures(referenceMotion, frameRate);
            if isfinite(referenceAmplitude) && referenceAmplitude > eps && ...
                    isfinite(outputAmplitude)
                metrics.errorAmplitudePercent = ...
                    100*abs(outputAmplitude-referenceAmplitude)/referenceAmplitude;
            else
                metrics.observations{end+1} = ...
                    'Error de amplitud no calculado: amplitud de referencia insuficiente.';
            end
            if isfinite(referenceFrequency) && isfinite(outputFrequency)
                metrics.errorFrequencyHz = ...
                    abs(outputFrequency-referenceFrequency);
            else
                metrics.observations{end+1} = ...
                    'Error de frecuencia no calculado: no se encontró un pico periódico resoluble.';
            end
            metrics.observations{end+1} = ...
                ['RMSE, SNR y errores se calculan sobre la señal proxy de ' ...
                'movimiento (RMS de diferencias de luminancia entre cuadros); ' ...
                'SSIM compara cuadros con la referencia ideal.'];
        catch exception
            metrics.observations{end+1} = ...
                ['No se pudieron calcular métricas contra la referencia: ' ...
                exception.message];
        end
    end

    function [amplitude, frequency] = motionSignalFeatures(signal, frameRate)
        amplitude = NaN;
        frequency = NaN;
        if numel(signal) < 8 || ~isfinite(frameRate) || frameRate <= 0
            return;
        end
        signal = signal(:)-mean(signal);
        amplitude = (max(signal)-min(signal))/2;
        if amplitude <= eps
            frequency = NaN;
            return;
        end
        sampleCount = numel(signal);
        window = 0.5-0.5*cos(2*pi*(0:sampleCount-1)'/(sampleCount-1));
        spectrum = abs(fft(signal.*window));
        lastPositiveBin = floor(sampleCount/2)+1;
        if lastPositiveBin < 2
            frequency = NaN;
            return;
        end
        positiveSpectrum = spectrum(2:lastPositiveBin);
        [peakMagnitude, peakIndex] = max(positiveSpectrum);
        if peakMagnitude <= eps
            frequency = NaN;
            return;
        end
        backgroundSpectrum = positiveSpectrum;
        backgroundSpectrum(peakIndex) = [];
        if ~isempty(backgroundSpectrum) && median(backgroundSpectrum) > 0 && ...
                peakMagnitude/median(backgroundSpectrum) < 3
            frequency = NaN;
            return;
        end
        bin = peakIndex+1;
        frequency = (bin-1)*frameRate/sampleCount;
    end

    function verified = isRealTimeVerified(evaluation)
        verified = false;
        if evaluation.processingRatio > 1 || ...
                ~isfinite(evaluation.maxFrameDelaySeconds) || ...
                ~isfinite(evaluation.fpsInput) || evaluation.fpsInput <= 0 || ...
                ~isfinite(evaluation.fpsProcessing) || ...
                evaluation.fpsProcessing < evaluation.fpsInput || ...
                evaluation.frameCount ~= evaluation.inputFrameCount
            return;
        end
        frameBudget = 1/evaluation.fpsInput;
        verified = evaluation.maxFrameDelaySeconds <= frameBudget;
    end

    function grayFrame = toGraySingle(frame)
        frame = im2single(frame);
        if size(frame, 3) == 3
            grayFrame = rgb2gray(frame);
        else
            grayFrame = frame;
        end
    end

    function parameters = parameterSummary(index, data)
        switch index
            case 1
                values = struct('Filtro', data.filter.Value, ...
                    'Alpha', data.alpha.Value, ...
                    'Lambda_c', data.lambda.Value, ...
                    'Croma', data.chroma.Value);
                if strcmp(data.filter.Value, 'IIR')
                    values.r1 = data.r1.Value;
                    values.r2 = data.r2.Value;
                    reader = VideoReader(data.inputPath);
                    values.Fs_Hz = reader.FrameRate;
                else
                    values.f_low_Hz = data.low.Value;
                    values.f_high_Hz = data.high.Value;
                    values.Fs_Hz = data.fs.Value;
                end
            case 2
                values = struct('Metodo', data.method.Value, ...
                    'Alpha', data.alpha.Value, ...
                    'f1_Hz', data.low.Value, ...
                    'f2_Hz', data.high.Value, ...
                    'Fs_Hz', data.fs.Value, ...
                    'Piramide', data.pyramid.Value);
                if strcmp(data.method.Value, 'Phase-Based (original)')
                    values.FiltroTemporal = data.filter.Value;
                    values.Sigma = data.sigma.Value;
                    values.ScaleVideo = 1;
                    values.AttenuateOtherFreq = false;
                    values.FrameSelection = 'all';
                else
                    switch data.method.Value
                        case 'Bilateral Video Magnification Filter'
                            values.EpsilonPixels = data.methodParameter.Value;
                            values.TargetHz = ...
                                (data.low.Value+data.high.Value)/2;
                            values.Scale = 1;
                        case 'Jerk-Aware Acceleration'
                            values.Beta = data.methodParameter.Value;
                            values.TargetHz = ...
                                (data.low.Value+data.high.Value)/2;
                            values.Scale = 1;
                            values.PropagationLevels = 5;
                        case 'Handheld Phase (RGOMP)'
                            values.Eta = data.methodParameter.Value;
                            values.MaxAtoms = data.maxAtoms.Value;
                            values.ROI = data.roiPosition;
                            values.Beta = 1;
                            values.FrequencyStep_Hz = 0.01;
                            values.RelativeTolerance = 0.05;
                            values.PropagationLevels = 5;
                            values.Scale = 1;
                    end
                end
            case 3
                values = struct('Alpha', data.alpha.Value, ...
                    'f_low_Hz', data.low.Value, ...
                    'f_high_Hz', data.high.Value, ...
                    'Fs_Hz', data.fs.Value, ...
                    'Sigma', 2, ...
                    'Levels', [], ...
                    'Overwrite', true, ...
                    'Verbose', false);
            otherwise
                error('GUI:UnknownAlgorithm', 'Algoritmo no reconocido.');
        end
        parameters = jsonencode(values);
    end

    function csvPath = appendEvaluationRecord(index, videoType)
        data = tabData{index};
        evaluation = data.evaluation;
        if isempty(evaluation) || evaluation.logged
            error('GUI:EvaluationAlreadyLogged', ...
                'Este procesamiento ya fue registrado o no tiene mediciones.');
        end
        evaluationFolder = fullfile(resultsRoot, 'Resultados_Evaluacion');
        ensureResultsFolder(evaluationFolder);
        csvPath = fullfile(evaluationFolder, ...
            'Evaluacion_Algoritmos_Magnificacion.csv');

        row = table( ...
            string(evaluation.id), ...
            string(datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss')), ...
            string(evaluation.algorithm), ...
            string(evaluation.inputPath), ...
            string(videoType), ...
            string(evaluation.resolution), ...
            evaluation.fpsInput, ...
            evaluation.frameCount, ...
            evaluation.durationSeconds, ...
            evaluation.processingSeconds, ...
            evaluation.fpsProcessing, ...
            evaluation.ramMaxMB, ...
            evaluation.ramIncrementalMB, ...
            evaluation.cpuAveragePercent, ...
            evaluation.snrDB, ...
            evaluation.ssim, ...
            evaluation.rmse, ...
            evaluation.errorAmplitudePercent, ...
            evaluation.errorFrequencyHz, ...
            string(evaluation.operationalClass), ...
            string(evaluation.parameters), ...
            string(evaluation.observations), ...
            'VariableNames', {'ID_Experimento', 'Fecha', 'Algoritmo', ...
            'Video', 'Tipo_Video', 'Resolucion', 'FPS_Entrada', ...
            'Numero_Cuadros', 'Duracion_Video_s', ...
            'Tiempo_Procesamiento_s', 'FPS_Procesamiento', ...
            'RAM_Maxima_MB', 'RAM_Incremental_MB', 'CPU_Promedio_pct', ...
            'SNR_dB', 'SSIM', 'RMSE', 'Error_Amplitud_pct', ...
            'Error_Frecuencia_Hz', 'Clasificacion_Operativa', ...
            'Parametros', 'Observaciones'});

        if isfile(csvPath)
            previousRows = readtable(csvPath);
            expectedNames = row.Properties.VariableNames;
            if ~isequal(previousRows.Properties.VariableNames, expectedNames)
                error('GUI:EvaluationCsvSchema', ...
                    'El CSV existente no coincide con el esquema esperado; no se modificó.');
            end
            if any(strcmp(string(previousRows.ID_Experimento), ...
                    string(evaluation.id)))
                return;
            end
            writetable(row, csvPath, ...
                'WriteMode', 'append', 'WriteVariableNames', false);
        else
            writetable(row, csvPath);
        end
    end

    function askToExportEvaluationExcel(csvPath)
        selection = uiconfirm(fig, ...
            '¿Desea actualizar también la copia Excel con todos los registros del CSV?', ...
            'Exportar evaluación a Excel', ...
            'Options', {'Sí', 'No'}, ...
            'DefaultOption', 'No', 'CancelOption', 'No');
        if strcmp(selection, 'Sí')
            evaluationTable = readtable(csvPath);
            excelPath = fullfile(fileparts(csvPath), ...
                'Evaluacion_Algoritmos_Magnificacion.xlsx');
            writetable(evaluationTable, excelPath);
        end
    end

    function restoreExportButton(index)
        if isempty(tabData{index})
            return;
        end
        data = tabData{index};
        if ~isempty(data.evaluation) && data.evaluation.logged
            data.exportButton.Enable = 'off';
        else
            data.exportButton.Enable = 'on';
        end
    end

end

function root = resolveToolFolder(projectRoot, folderName)
    candidates = { ...
        fullfile(projectRoot, folderName), ...
        fullfile(projectRoot, '..', folderName), ...
        fullfile(getenv('USERPROFILE'), 'Desktop', folderName)};
    root = candidates{1};
    for candidateIndex = 1:numel(candidates)
        if isfolder(candidates{candidateIndex})
            root = candidates{candidateIndex};
            return;
        end
    end
end

function index = algorithmIndex(algorithmName)
    switch algorithmName
        case 'EVM'
            index = 1;
        case 'Phase-Based'
            index = 2;
        case 'Riesz'
            index = 3;
        otherwise
            error('GUI:UnknownAlgorithm', 'Algoritmo no reconocido.');
    end
end

function label = addParameterLabel(parent, row, column, text)
    label = uilabel(parent, 'Text', text, ...
        'HorizontalAlignment', 'right');
    label.Layout.Row = row;
    label.Layout.Column = column - 1;
end

function field = addNumberField(parent, row, column, labelText, defaultValue)
    label = addParameterLabel(parent, row, column, labelText);
    field = uieditfield(parent, 'numeric', ...
        'Value', defaultValue, ...
        'Limits', [-Inf Inf]);
    field.Layout.Row = row;
    field.Layout.Column = column;
    field.UserData = label;
end

function field = addDropDown(parent, row, column, labelText, items, defaultValue)
    label = addParameterLabel(parent, row, column, labelText);
    field = uidropdown(parent, ...
        'Items', items, ...
        'Value', defaultValue);
    field.Layout.Row = row;
    field.Layout.Column = column;
    field.UserData = label;
end

function setVisible(field, isVisible)
    visibility = visibilityText(isVisible);
    field.Visible = visibility;
    field.UserData.Visible = visibility;
end

function visibility = visibilityText(isVisible)
    if isVisible
        visibility = 'on';
    else
        visibility = 'off';
    end
end

function closeIfValid(figureHandle)
    if isgraphics(figureHandle)
        close(figureHandle);
    end
end

function value = fieldValue(field, fieldName)
    value = field.Value;
    if ~isnumeric(value) || ~isscalar(value) || isnan(value) || isinf(value)
        error('GUI:InvalidParameter', '%s debe ser un número finito.', fieldName);
    end
end

function validateVideo(videoPath)
    if isempty(videoPath) || ~isfile(videoPath)
        error('GUI:NoVideo', 'Primero seleccione un video de entrada válido.');
    end
    reader = VideoReader(videoPath);
    if reader.Duration <= 0 || reader.FrameRate <= 0
        error('GUI:InvalidVideo', 'El archivo no contiene un video válido.');
    end
end

function validateBand(lowHz, highHz, samplingRate)
    if samplingRate <= 0
        error('GUI:InvalidSamplingRate', 'F_s debe ser mayor que cero.');
    end
    if ~(lowHz > 0 && highHz > lowHz && highHz < samplingRate/2)
        error('GUI:InvalidBand', ...
            'Requiere 0 < f_1 < f_2 < F_s/2 (límite de Nyquist).');
    end
end

function ensureResultsFolder(folder)
    if ~exist(folder, 'dir')
        [created, message] = mkdir(folder);
        if ~created
            error('GUI:CreateFolder', 'No se pudo crear %s: %s', folder, message);
        end
    end
end

function tempFolder = createTemporaryOutputFolder(resultsFolder)
    tempFolder = tempname(resultsFolder);
    [created, message] = mkdir(tempFolder);
    if ~created
        error('GUI:CreateTempFolder', ...
            'No se pudo crear la carpeta temporal: %s', message);
    end
end

function removeTemporaryOutputFolder(tempFolder)
    if exist(tempFolder, 'dir')
        [removed, message] = rmdir(tempFolder, 's');
        if ~removed
            error('GUI:RemoveTempFolder', ...
                'No se pudo limpiar la carpeta temporal %s: %s', tempFolder, message);
        end
    end
end

function outputPath = uniqueOutputPath(folder, videoStem, algorithmTag)

    baseName = [videoStem '_' algorithmTag];
    outputPath = fullfile(folder, [baseName '.avi']);
    suffix = 1;
    while isfile(outputPath)
        outputPath = fullfile(folder, ...
            [baseName '_' num2str(suffix) '.avi']);
        suffix = suffix + 1;
    end
end

function moveProcessedFile(sourcePath, destinationPath)
    if ~isfile(sourcePath)
        error('GUI:MissingOutput', ...
            'El algoritmo terminó sin generar el archivo esperado: %s', sourcePath);
    end
    [moved, message] = movefile(sourcePath, destinationPath);
    if ~moved
        error('GUI:MoveOutput', 'No se pudo guardar el resultado: %s', message);
    end
end
