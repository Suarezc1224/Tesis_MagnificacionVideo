% GUI_MAGNIFICATION Interfaz para magnificacion Euleriana de video.
% Ejecute este archivo desde MATLAB para abrir la interfaz.
%
% La interfaz integra los algoritmos de EVM, PVM y Riesz y los
% métodos añadidos en PVM/metodos. El progreso se informa en porcentaje y los
% videos de entrada/salida solo se decodifican al solicitar reproducción.



function fig = gui_magnification(visibility, resultsRoot)
    if nargin<1, visibility='on'; end
    projectRoot = fileparts(mfilename('fullpath'));
    if nargin<2, resultsRoot = fullfile(fileparts(projectRoot), 'resultados'); end
    configurar_vm();

    busy = false; busyControls = []; busyEnables = {};
    previewRoot = createTemporaryOutputFolder(tempdir);
    tabData = cell(1, 3);

    fig = uifigure( ...
        'Visible', visibility, ...
        'Name', 'AlgorritmoVM | Magnificación de video', ...
        'Position', [100 80 1280 820], ...
        'WindowState', 'maximized', ...
        'AutoResizeChildren', 'off', ...
        'Color', [0.96 0.97 0.98], ...
        'CloseRequestFcn', @closeApplication, ...
        'DeleteFcn', @liberarVentana);

    mainGrid = uigridlayout(fig, [3 1]);
    mainGrid.RowHeight = {68, '1x', 30};
    mainGrid.Padding = [14 12 14 10];
    mainGrid.RowSpacing = 8;
    mainGrid.BackgroundColor = [0.95 0.97 0.99];

    headerPanel = uipanel(mainGrid, ...
        'BackgroundColor', [0.04 0.22 0.38], ...
        'BorderType', 'none');
    headerPanel.Layout.Row = 1;
    headerGrid = uigridlayout(headerPanel, [1 4]);
    headerGrid.ColumnWidth = {'1x', 135, 170, 170};
    headerGrid.Padding = [16 10 12 10];
    headerGrid.ColumnSpacing = 16;
    headerGrid.BackgroundColor = [0.04 0.22 0.38];

    uilabel(headerGrid, ...
        'Text', 'Magnificación de video', ...
        'FontSize', 16, ...
        'FontWeight', 'bold', ...
        'FontColor', [1 1 1], ...
        'HorizontalAlignment', 'left', ...
        'VerticalAlignment', 'center', ...
        'WordWrap', 'on');

    uibutton(headerGrid, 'Text', 'Reducir video', ...
        'Tooltip', 'Recortar por segundos y reducir la resolución antes de magnificar', ...
        'FontWeight', 'bold', 'ButtonPushedFcn', @openReducer);
    uibutton(headerGrid, 'Text', 'Evaluar videos y gráficas', ...
        'FontWeight', 'bold', 'ButtonPushedFcn', @openEvaluator);
    uibutton(headerGrid, 'Text', 'Comparar tres métodos', ...
        'Tooltip','Ver el original y los tres métodos, comparar costos o generar un lote', ...
        'FontWeight','bold','ButtonPushedFcn',@openComparison);
    footer = uilabel(mainGrid, ...
        'Text', '1 Seleccione un video   /   2 Configure y procese   /   3 Revise y guarde', ...
        'FontColor', [0.25 0.34 0.43], 'FontSize', 11);
    footer.Layout.Row = 3;
    tabs = uitabgroup(mainGrid);
    tabs.Layout.Row = 2;
    evmTab = uitab(tabs, 'Title', 'EVM · Intensidad');
    phaseTab = uitab(tabs, 'Title', 'PVM · Fase');
    rieszTab = uitab(tabs, 'Title', 'Riesz · Pirámide');

    tabData{1} = buildEvmTab(evmTab);
    tabData{2} = buildPhaseTab(phaseTab);
    tabData{3} = buildRieszTab(rieszTab);
    for i=1:3
        tabData{i}.low.Tag='CorteInferior';
        tabData{i}.high.Tag='CorteSuperior';
    end
    fig.SizeChangedFcn = @resizeInterface;
    resizeInterface();

    function resizeInterface(~, ~)
        narrow = fig.Position(3) < 900;
        for n = 1:numel(tabData)
            data = tabData{n};
            if isempty(data), continue; end
            params = findall(data.parameterPanel, 'Type', 'uigridlayout');
            params.Scrollable = 'on';
            parameterHeight = 96;
            if narrow
                data.filterGrid.ColumnWidth = {50,127,90,'1x',46,130};
                data.extraGrid.ColumnWidth = {170,88,65,82,66,48,125,'1x'};
                filterHeight = 44;
                data.actionGrid.ColumnWidth = {'1x',155,16,88,128,108};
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
                data.filterGrid.ColumnWidth = {65,180,110,'1x',65,180};
                data.extraGrid.ColumnWidth = {208,100,90,100,90,60,150,'1x'};
                filterHeight = 44;
                data.actionGrid.ColumnWidth = {145,165,18,100,135,128};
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
            data.tabGrid.RowHeight = {38, filterHeight, parameterHeight, 92, 38, '1x', 34, 28};
        end
    end

    function data = buildBaseTab(tab, algorithmName, runLabel, runCallback)
        tabGrid = uigridlayout(tab, [8 1]);
        tabGrid.RowHeight = {38,44,96,92,38,'1x',34,28};
        tabGrid.Padding = [12 10 12 8];
        tabGrid.RowSpacing = 8;
        tabGrid.BackgroundColor = [0.95 0.97 0.99];

        fileGrid = uigridlayout(tabGrid, [1 2]);
        fileGrid.Layout.Row = 1;
        fileGrid.ColumnWidth = {150, '1x'};
        fileGrid.BackgroundColor = [0.95 0.97 0.99];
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

        filterGrid = uigridlayout(tabGrid,[1 6],'ColumnWidth',{65,180,110,'1x',65,180}, ...
            'BackgroundColor',[0.88 0.94 0.96],'ColumnSpacing',6,'Padding',[8 6 8 6]);
        filterGrid.Layout.Row = 2;
        addParameterLabel(filterGrid,1,2,'Base');
        base = uilabel(filterGrid,'FontWeight','bold','Tag','BaseTemporal');
        base.Layout.Row = 1;
        base.Layout.Column = 2;
        switch algorithmName
            case 'EVM', base.UserData='Wu et al. (2012)';
            case 'Phase-Based', base.UserData='Wadhwa et al. (2013)';
            case 'Riesz', base.UserData='Wadhwa et al. (2014)';
        end
        addParameterLabel(filterGrid,1,4,'Filtro temporal');
        fixed = uilabel(filterGrid,'FontWeight','bold','Tag','FiltroFijo','Visible','off');
        fixed.Layout.Row = 1;
        fixed.Layout.Column = 4;
        channel = addDropDown(filterGrid,1,6,'Canal',{'Crominancia I/Q','Luminancia Y'},'Crominancia I/Q');
        channel.ItemsData = {'IQ','Y'};
        channel.Value = 'IQ';
        channel.Tag = 'CanalColor';
        setVisible(channel,false);
        extraPanel = uipanel(tabGrid,'Title','Complementos','Tag','Complementos', ...
            'BackgroundColor',[1 1 1],'ForegroundColor',[0.04 0.28 0.39],'FontWeight','bold');
        extraPanel.Layout.Row = 4;
        extraGrid = uigridlayout(extraPanel,[2 8],'RowHeight',{27,30},'ColumnSpacing',5, ...
            'RowSpacing',1,'Padding',[6 3 6 3],'Scrollable','on','BackgroundColor',[1 1 1]);
        filterHint = uilabel(extraGrid,'Text','','WordWrap','on','FontSize',11, ...
            'FontColor',[0.10 0.23 0.31]);
        filterHint.Layout.Row = 2;
        filterHint.Layout.Column = [4 8];
        denoise = uicheckbox(extraGrid,'Text','Reducir ruido ISO','Tag','DenoiseISO', ...
            'Value',false,'Tooltip','Preprocesamiento espacial por cuadro antes de magnificar.');
        denoise.Layout.Row = 2;
        denoise.Layout.Column = 1;
        strength = uidropdown(extraGrid,'Tag','NivelDenoiseISO','Enable','off', ...
            'Items',{'Video · Jin (2025)','Foto · Rabie (2004)','Wiener · Suave','Wiener · Medio','Wiener · Fuerte'}, ...
            'ItemsData',{'Jin2025','Rabie2004',3,6,10},'Value','Jin2025', ...
            'Tooltip',['Jin adaptado usa hasta cinco cuadros y puede atenuar señales pequeñas. ' ...
                'Rabie y Wiener tratan cada cuadro por separado. No se lee el ISO.']);
        strength.Layout.Row = 2;
        strength.Layout.Column = [2 3];
        denoise.ValueChangedFcn = @(src,~) set(strength,'Enable',visibilityText(src.Value));
        parameterPanel = uipanel(tabGrid, ...
            'Title', 'Parámetros de magnificación y muestreo', ...
            'BackgroundColor', [1 1 1]);
        parameterPanel.Layout.Row = 3;

        actionGrid = uigridlayout(tabGrid, [1 6]);
        actionGrid.Layout.Row = 5;
        actionGrid.ColumnWidth = {145,165,18,100,135,128};
        actionGrid.BackgroundColor = [0.95 0.97 0.99];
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
            'Text', 'Reproducir ambos videos', 'Enable', 'off');
        playButton.Layout.Column = 2;
        playButton.Tag='ReproducirVistaVM';
        playbackLamp = uilamp(actionGrid, 'Color', [0.8 0.1 0.1]);
        playbackLamp.Layout.Column = 3;
        playbackLabel = uilabel(actionGrid, 'Text', 'En pausa');
        playbackLabel.Layout.Column = 4;

        previewGrid = uigridlayout(tabGrid, [1 2]);
        previewGrid.Layout.Row = 6;
        previewGrid.ColumnWidth = {'1x', '1x'};
        previewGrid.BackgroundColor = [0.95 0.97 0.99];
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
            'Text', 'Guardar resultado', ...
            'BackgroundColor', [0.10 0.48 0.36], 'FontColor', [1 1 1], ...
            'Enable', 'off', ...
            'ButtonPushedFcn', @(~, ~) exportProcessedVideo(algorithmIndex(algorithmName)));
        exportButton.Layout.Column = 5;
        expandButton=uibutton(actionGrid,'Text','Ampliar videos','Tag','AmpliarVideosVM', ...
            'Enable','off','Tooltip','Ver original, procesado o ambos en pantalla completa', ...
            'ButtonPushedFcn',@(~,~) ampliar(algorithmIndex(algorithmName)));
        expandButton.Layout.Column=6;
        for eje=[inputAxes outputAxes]
            eje.Tag='PanelVideoVM';
            disableDefaultInteractivity(eje);
            eje.Toolbar.Visible='off';
        end
        inputAxes.XTick = [];
        inputAxes.YTick = [];
        outputAxes.XTick = [];
        outputAxes.YTick = [];
        inputAxes.Visible = 'off';
        outputAxes.Visible = 'off';

        index=algorithmIndex(algorithmName);
        reproductor=vmmReproduccionPar(tabGrid,{inputAxes,outputAxes},playButton, ...
            @() detenerOtros(index),@(playing) setPlaybackStatus(index,playing));
        reproductor.panel.Layout.Row=7;
        statusLabel = uilabel(tabGrid, 'Text', ...
            'Sin procesar. fs debe representar la captura, incluso en videos a camara lenta.', ...
            'WordWrap', 'on', 'FontColor', [0.25 0.34 0.43], 'FontSize', 11);
        statusLabel.Layout.Row = 8;
        data = struct('inputPath', '', 'outputPath', '', 'reproductor',reproductor, ...
            'statusLabel', statusLabel, 'processingSeconds', NaN, 'resultParameters', struct, ...
            'resultTag', '', 'resultStem', '', 'tempFolder', '', ...
            'roiPosition', [], 'evaluation', [], ...
            'pathField', pathField, 'playButton', playButton, ...
            'parameterPanel', parameterPanel, 'filterGrid', filterGrid, ...
            'filterHint', filterHint, 'inputAxes', inputAxes, ...
            'outputAxes', outputAxes, 'runButton', runButton, ...
            'exportButton', exportButton, 'expandButton',expandButton, ...
            'playbackLamp', playbackLamp, 'playbackLabel', playbackLabel, ...
            'tabGrid', tabGrid, 'actionGrid', actionGrid, 'previewGrid', previewGrid, ...
            'inputPanel', inputPanel, 'outputPanel', outputPanel);
        fileGrid.ColumnWidth = {150,'1x',46,128,62,146};
        data.denoise=denoise; data.strength=strength;
        data.base=base; data.fixed=fixed;
        data.channel=channel; data.extraGrid=extraGrid;
        data.mode = addDropDown(fileGrid,1,4,'Modo',{'Movimiento','Color'},'Movimiento');
        data.mode.Tag = 'ModoMagnificacion';
        data.mode.UserData.FontWeight = 'bold';
        data.memoria=addDropDown(fileGrid,1,6,'Memoria', ...
            {'Automática','Bloques · 4 MiB','Bloques · 16 MiB','En RAM'},'Automática');
        data.memoria.Tag='MemoriaRGB';
        data.memoria.Tooltip=['Automática usa archivos temporales para pilas grandes. ' ...
            'Los MiB indican el tamaño de las series por bloque, no la RAM total.'];
        data.memFija=uilabel(fileGrid,'Text','Cuadro a cuadro','Tag','MemoriaFija');
        data.memFija.Layout.Row=1; data.memFija.Layout.Column=6;
    end

    function data = buildEvmTab(tab)
        data = buildBaseTab(tab, 'EVM', 'Ejecutar EVM', @runEvm);
        pGrid = uigridlayout(data.parameterPanel, [2 8]);
        pGrid.ColumnWidth = {105, '1x', 88, '1x', 88, '1x', 90, '1x'};
        pGrid.RowHeight = {26,26};
        pGrid.BackgroundColor = [1 1 1];
        pGrid.Padding = [6 4 6 4];
        pGrid.RowSpacing = 4;
        pGrid.ColumnSpacing = 5;

        data.filter = uidropdown(data.filterGrid,'Items',{'Ideal · FFT','Diferencia de Butterworth','Diferencia de IIR'}, ...
            'ItemsData',{'Ideal','Butterworth','IIR'},'Value','Butterworth','Tag','FiltroReferencia');
        data.filter.Layout.Row=1; data.filter.Layout.Column=4;
        data.alpha = addNumberField(pGrid, 1, 4, 'Alpha', 20);
        data.lambda = addNumberField(pGrid, 1, 6, 'Lambda_c', 16);
        data.chroma = addNumberField(pGrid, 1, 8, 'Croma', 0);
        data.low = addNumberField(pGrid, 2, 2, 'f_low (Hz)', 0.5);
        data.high = addNumberField(pGrid, 2, 4, 'f_high (Hz)', 2);
        data.fs = addNumberField(pGrid, 1, 2, 'F_s (Hz)', 30);
        data.r1 = addNumberField(pGrid, 2, 2, 'r1 (IIR)', 0.4);
        data.r2 = addNumberField(pGrid, 2, 4, 'r2 (IIR)', 0.05);
        data = addGuidedControls(data);
        data = addColorControls(data,pGrid,true);
        data.filter.ValueChangedFcn = @updateEvmControls;
        data.mode.ValueChangedFcn = @updateEvmControls;
        data.colorMethod.ValueChangedFcn = @updateEvmControls;
        data.channel.ValueChangedFcn = @updateEvmControls;
        updateEvmControls();

        function updateEvmControls(~, ~)
            color = strcmp(data.mode.Value,'Color');
            refreshTemporal(data);
            data.guidedEnabled.Visible = visibilityText(~color);
            setVisible(data.lambda,~color);
            setVisible(data.chroma,~color);
            setVisible(data.r1,false);
            setVisible(data.r2,false);
            updateColorControls(data,color);
            if color, return; end
            data.runButton.Text = 'Ejecutar EVM';
            isIir = strcmp(data.filter.Value,'IIR');
            data.filterHint.Text = 'El filtro guiado suaviza el incremento de luminancia antes de recomponer el video.';
            setVisible(data.low, ~isIir);
            setVisible(data.high, ~isIir);
            setVisible(data.fs, true);
            setVisible(data.r1, isIir);
            setVisible(data.r2, isIir);
        end
    end

    function data = buildPhaseTab(tab)
        data = buildBaseTab(tab, 'Phase-Based', 'Ejecutar Fase', @runPhase);
        pGrid = uigridlayout(data.parameterPanel, [2 8]);
        pGrid.ColumnWidth = {110, '1x', 92, '1x', 92, '1x', 110, '1x'};
        pGrid.RowHeight = {26,26};
        pGrid.BackgroundColor = [1 1 1];
        pGrid.Padding = [6 4 6 4];
        pGrid.RowSpacing = 4;
        pGrid.ColumnSpacing = 5;

        methods = {'Phase-Based (original)', 'Phase-Based + Guided Filter', ...
            'Phase-Based + GDGIF', 'Bilateral Video Magnification Filter', ...
            'Jerk-Aware Acceleration', 'Handheld Phase (RGOMP)'};
        data.method = uidropdown(data.extraGrid,'Items',methods,'Value',methods{1},'Tag','ComplementoPVM');
        data.method.Layout.Row=1; data.method.Layout.Column=1;
        data.method.ItemsData = methods;
        data.method.Items = {'Sin complemento', 'Guided Filter 2D', ...
            'GDGIF por escala', 'Bilateral (BVMF)', 'Jerk-Aware', 'Handheld (RGOMP)'};
        data.alpha = addNumberField(pGrid, 1, 4, 'Alpha', 15);
        data.low = addNumberField(pGrid, 1, 6, 'f_1 (Hz)', 0.5);
        data.high = addNumberField(pGrid, 1, 8, 'f_2 (Hz)', 2);
        data.fs = addNumberField(pGrid, 1, 2, 'F_s (Hz)', 30);
        data.filter = uidropdown(data.filterGrid,'Tag','FiltroReferencia', ...
            'Items',{'FIR · Hamming','Diferencia de Butterworth','Diferencia de IIR'}, ...
            'ItemsData',{'FIRWindowBP','differenceOfButterworths','differenceOfIIR'},'Value','FIRWindowBP');
        data.filter.Layout.Row=1; data.filter.Layout.Column=4;
        data.pyramid = addDropDown(pGrid, 2, 4, 'Pirámide', ...
            {'octave', 'halfOctave', 'smoothHalfOctave', 'quarterOctave'}, ...
            'halfOctave');
        data.sigma = addNumberField(pGrid, 2, 6, 'σ espacial (px)', 3);
        data.methodParameter = addNumberField(data.extraGrid,1,3,'epsilon (px)',0.25);
        data.methodParameter.Limits = [0 Inf];
        data.methodParameterLabel = data.methodParameter.UserData;
        data.maxAtoms = addNumberField(data.extraGrid,1,5,'OMP átomos',3);
        data.roiLabel = addParameterLabel(data.extraGrid,1,7,'Región');
        data.roiButton = uibutton(data.extraGrid,'push','Text','Seleccionar ROI...', ...
            'ButtonPushedFcn',@selectHandheldROI);
        data.roiButton.Layout.Row=1; data.roiButton.Layout.Column=7;
        data.gdgifRadius = addNumberField(data.extraGrid,1,3,'Radio GDGIF',8);
        data.gdgifMu = addNumberField(data.extraGrid,1,5,'μ GDGIF',1e-4);
        data.guidedRadius = addNumberField(data.extraGrid,1,3,'Radio GF (px)',4);
        data.guidedEpsilon = addNumberField(data.extraGrid,1,5,'ε GF',0.01);
        data = addColorControls(data,pGrid,false);
        data.colorMethod.ValueChangedFcn = @updatePhaseMethodControls;
        data.channel.ValueChangedFcn = @updatePhaseMethodControls;
        data.method.ValueChangedFcn = @updatePhaseMethodControls;
        data.mode.ValueChangedFcn = @updatePhaseMethodControls;
        updatePhaseMethodControls();

        function updatePhaseMethodControls(~, ~)
            method = data.method.Value;
            color = strcmp(data.mode.Value,'Color');
            data.method.Visible = visibilityText(~color);
            refreshTemporal(data);
            setVisible(data.pyramid,~color);
            if color
                for field = {'sigma','guidedRadius','guidedEpsilon','gdgifRadius', ...
                        'gdgifMu','methodParameter','maxAtoms'}
                    setVisible(data.(field{1}),false);
                end
                data.roiLabel.Visible = 'off';
                data.roiButton.Visible = 'off';
                updateColorControls(data,true);
                return
            end
            isGdgif = strcmp(method, 'Phase-Based + GDGIF');
            isGuided = strcmp(method, 'Phase-Based + Guided Filter');
            isOriginal = strcmp(method, 'Phase-Based (original)') || isGdgif || isGuided;
            setVisible(data.guidedRadius, isGuided);
            setVisible(data.guidedEpsilon, isGuided);
            isBilateral = strcmp(method, 'Bilateral Video Magnification Filter');
            isJerk = strcmp(method, 'Jerk-Aware Acceleration');
            isHandheld = strcmp(method, 'Handheld Phase (RGOMP)');
            setVisible(data.gdgifRadius, isGdgif);
            setVisible(data.gdgifMu, isGdgif);
            setVisible(data.sigma, isOriginal);
            setVisible(data.methodParameter, ~isOriginal);
            setVisible(data.maxAtoms, isHandheld);
            data.roiButton.Visible = visibilityText(isHandheld);
            data.roiLabel.Visible = visibilityText(isHandheld);
            data.methodParameterLabel.Visible = visibilityText(~isOriginal);
            if isOriginal
                data.methodParameterLabel.Text = 'Parámetro';
                data.filterHint.Text = 'Amplifica la fase en la banda elegida. Ajuste el filtro temporal y el suavizado.';
                data.runButton.Text = 'Ejecutar PVM';
                if isGuided
                    data.filterHint.Text = 'Filtra el incremento de luminancia de cada cuadro con la luminancia original como guía.';
                elseif isGdgif
                    data.filterHint.Text = 'Filtra el detalle reconstruido por escala. Ajuste el radio y la regularización μ.';
                end
            elseif isBilateral
                data.methodParameterLabel.Text = 'epsilon (px)';
                data.methodParameter.Value = 0.25;
                data.filterHint.Text = 'ε limita el desplazamiento en píxeles. La frecuencia objetivo es el centro de la banda.';
                data.runButton.Text = 'Ejecutar BVMF';
            elseif isJerk
                data.methodParameterLabel.Text = 'beta JAF';
                data.methodParameter.Value = 1;
                data.filterHint.Text = 'β regula la supresión de cambios abruptos. La frecuencia objetivo es el centro de la banda.';
                data.runButton.Text = 'Ejecutar Jerk-Aware';
            else
                data.methodParameterLabel.Text = 'eta fondo';
                data.methodParameter.Value = 0.1;
                data.filterHint.Text = 'Seleccione la región del objeto. η regula cuánto movimiento se conserva fuera de ella.';
                data.runButton.Text = 'Ejecutar RGOMP';
            end
        end
    end

    function data = buildRieszTab(tab)
        data = buildBaseTab(tab, 'Riesz', 'Ejecutar Riesz', @runRiesz);
        pGrid = uigridlayout(data.parameterPanel, [2 6]);
        pGrid.ColumnWidth = {110, '1x', 110, '1x', 110, '1x'};
        pGrid.RowHeight = {26,26};
        pGrid.RowSpacing = 4;
        pGrid.BackgroundColor = [1 1 1];
        pGrid.Padding = [6 4 6 4];
        pGrid.ColumnSpacing = 6;
        data.alpha = addNumberField(pGrid, 1, 2, 'Alpha', 10);
        data.low = addNumberField(pGrid, 1, 4, 'f_low (Hz)', 0.8);
        data.high = addNumberField(pGrid, 1, 6, 'f_high (Hz)', 1.2);
        data.fs = addNumberField(pGrid, 2, 2, 'F_s (Hz)', 30);
        data.filterHint.Text = 'Tras el filtrado temporal se suaviza la fase por escala con un núcleo gaussiano ponderado por amplitud.';
        data.sigma = addNumberField(pGrid, 2, 4, 'σ espacial (px)', 2);
        data.sigma.Limits = [0 Inf];
        data.sigma.LowerLimitInclusive = 'off';
        data = addGuidedControls(data);
        data = addColorControls(data,pGrid,false);
        data.colorMethod.ValueChangedFcn = @updateRieszMode;
        data.channel.ValueChangedFcn = @updateRieszMode;
        motionHint = data.filterHint.Text;
        data.mode.ValueChangedFcn = @updateRieszMode;
        data.fs.Tooltip = ...
            'Se carga el FPS del archivo. Edite F_s si conoce la tasa de captura de los fotogramas.';
        updateRieszMode();
        function updateRieszMode(~,~)
            color = strcmp(data.mode.Value,'Color');
            setVisible(data.sigma,~color);
            data.guidedEnabled.Visible = visibilityText(~color);
            refreshTemporal(data);
            updateColorControls(data,color);
            if ~color
                data.filterHint.Text = motionHint;
                data.runButton.Text = 'Ejecutar Riesz';
            end
        end
    end

    function selectInputVideo(algorithmName)
        if busy, return; end
        [fileName, folderName] = uigetfile( ...
            {'*.mp4;*.avi;*.mov;*.m4v', 'Videos (*.mp4, *.avi, *.mov, *.m4v)'}, ...
            ['Seleccionar video de entrada - ' algorithmName]);
        if isequal(fileName, 0)
            return;
        end
        loadInputVideo(algorithmIndex(algorithmName), fullfile(folderName, fileName), []);
    end

    function openReducer(~, ~)
        if busy, return; end
        index = find([evmTab phaseTab rieszTab] == tabs.SelectedTab, 1);
        for k = 1:numel(tabData), stopPreview(k); end
        data = tabData{index};
        pending = ~isempty(data.outputPath) && ~data.evaluation.logged;
        gui_reducir_video(data.inputPath, fullfile(resultsRoot,'Videos_reducidos'), ...
            @useClip, pending, fig.Visible);

        function useClip(source, clip)
            captureFs = [];
            if strcmp(source, data.inputPath)
                captureFs = data.fs.Value;
            end
            loadInputVideo(index, clip, captureFs);
        end
    end

    function loadInputVideo(index, videoPath, captureFs)
        try
            videoFps = tabData{index}.reproductor.cargar({videoPath});
        catch exception
            uialert(fig, exception.message, 'No se pudo previsualizar el video');
            return;
        end
        clearProcessedPreview(index);
        tabData{index}.inputPath = videoPath;
        tabData{index}.expandButton.Enable='on';
        tabData{index}.playButton.Enable='on';
        setPlaybackStatus(index,false);
        tabData{index}.pathField.Value = videoPath;
        tabData{index}.pathField.Tooltip = videoPath;
        if index == 2
            tabData{index}.roiPosition = [];
            tabData{index}.roiButton.Text = 'Seleccionar ROI...';
            tabData{index}.roiButton.Tooltip = '';
        end
        if isempty(captureFs), captureFs = videoFps; end
        tabData{index}.fs.Value = captureFs;
        [~,nombre,extension] = fileparts(videoPath);
        tabData{index}.statusLabel.Text = sprintf( ...
            '%s%s  ·  %.5g fps de reproducción. Verifique la frecuencia de captura F_s antes de procesar.', ...
            nombre,extension,videoFps);
    end

    function runEvm(~, ~)
        if busy, return; end
        configurar_vm('EVM');
        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>
        data = tabData{1};
        try
            validateVideo(data.inputPath);
            captureFs = fieldValue(data.fs, 'fs de captura');
            if captureFs<=0, error('GUI:Fs', 'fs de captura debe ser positiva.'); end
            alpha = fieldValue(data.alpha, 'Alpha');
            if strcmp(data.mode.Value,'Color')
                runColor(1,'EVM',data);
                return
            end
            lambda = fieldValue(data.lambda, 'Lambda_c');
            chroma = fieldValue(data.chroma, 'Croma');
            if alpha < 0 || lambda <= 0
                error('GUI:InvalidEVMParameters', ...
                    'Alpha debe ser no negativo y Lambda_c debe ser mayor que cero.');
            end
            [~,filterName] = temporalActivo(data);
            [guidedRadius,guidedEpsilon] = activeGuidedOptions(data);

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
            drawnow limitrate nocallbacks;
            etapa = beginProcessingEvaluation(1, ['EVM/' filterName], ...
                data.inputPath, parameterSummary(1, data));
            try
                progressFcn = @(fraction,message) reportProcessingProgress(1,progress,fraction,message);
                [source,releaseISO] = processingInput(1,tempFolder,progress); %#ok<ASGLU>
                bytes=[];
                switch filterName
                    case 'Ideal'
                        [generatedPath,bytes] = amplify_spatial_lpyr_temporal_ideal( ...
                            source, tempFolder, alpha, lambda, ...
                            lowHz, highHz, fs, chroma, progressFcn, guidedRadius, guidedEpsilon, etapa, ...
                            struct('MemoriaMB',cuotaRGB(data)));
                    case 'Butterworth'
                        generatedPath = amplify_spatial_lpyr_temporal_butter( ...
                            source, tempFolder, alpha, lambda, ...
                            lowHz, highHz, fs, chroma, progressFcn, guidedRadius, guidedEpsilon, etapa);
                    case 'IIR'
                        generatedPath = amplify_spatial_lpyr_temporal_iir( ...
                            source, tempFolder, alpha, lambda, ...
                            r1, r2, chroma, progressFcn, guidedRadius, guidedEpsilon, etapa);
                end
                etapa('Escritura');
                moveProcessedFile(generatedPath, outputPath);
                elapsed = completeProcessingEvaluation(1,outputPath,bytes);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(1, data.inputPath, outputPath, tempFolder, stem, tag, elapsed);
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
            captureFs = fieldValue(data.fs, 'fs de captura');
            if captureFs<=0, error('GUI:Fs', 'fs de captura debe ser positiva.'); end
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
            data.roiButton.Text = 'Cambiar ROI...';
            data.roiButton.Tooltip = sprintf('ROI: [%.0f %.0f %.0f %.0f] px', ...
                data.roiPosition);
        catch exception
            reportFailure('No se pudo seleccionar la ROI', exception);
        end
    end

    function runPhase(~, ~)
        if busy, return; end
        configurar_vm('PVM');
        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>
        data = tabData{2};
        try
            validateVideo(data.inputPath);
            captureFs = fieldValue(data.fs, 'fs de captura');
            if captureFs<=0, error('GUI:Fs', 'fs de captura debe ser positiva.'); end
            alpha = fieldValue(data.alpha, 'Alpha');
            lowHz = fieldValue(data.low, 'f_1');
            highHz = fieldValue(data.high, 'f_2');
            fs = fieldValue(data.fs, 'F_s');
            if alpha < 0
                error('GUI:InvalidAlpha', 'Alpha debe ser mayor o igual que cero.');
            end
            if strcmp(data.mode.Value,'Color')
                runColor(2,'PVM',data);
                return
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

            if any(strcmp(method, {'Phase-Based (original)', 'Phase-Based + Guided Filter', 'Phase-Based + GDGIF'}))
                sigma = fieldValue(data.sigma, 'Sigma');
                if sigma < 0
                    error('GUI:InvalidSigma', ...
                        'Sigma debe ser mayor o igual que cero.');
                end
                tag = resultTag(data, 'PVM');
                guidedRadius = 0;
                guidedEpsilon = 0.01;
                if strcmp(method, 'Phase-Based + Guided Filter')
                    guidedRadius = fieldValue(data.guidedRadius, 'Radio GF');
                    guidedEpsilon = fieldValue(data.guidedEpsilon, 'Epsilon GF');
                    if guidedRadius < 1 || fix(guidedRadius) ~= guidedRadius || guidedEpsilon <= 0
                        error('GUI:GuidedFilter', 'Use radio entero positivo y epsilon mayor que cero.');
                    end
                    tag = sprintf('%s_GF2D_r%d_eps%.12g', tag, guidedRadius, guidedEpsilon);
                end
                gdgifRadius = 0; gdgifMu = 1e-4;
                if strcmp(method, 'Phase-Based + GDGIF')
                    gdgifRadius = fieldValue(data.gdgifRadius, 'Radio GDGIF');
                    gdgifMu = fieldValue(data.gdgifMu, 'Mu GDGIF');
                    if gdgifRadius < 1 || gdgifRadius ~= fix(gdgifRadius) || gdgifMu <= 0
                        error('GUI:GDGIF', 'GDGIF requiere radio entero positivo y mu > 0.');
                    end
                    tag = [tag '_GDGIF_r' num2str(gdgifRadius) '_mu' num2str(gdgifMu)];
                end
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

            if ~any(strcmp(method, {'Phase-Based (original)', 'Phase-Based + Guided Filter', 'Phase-Based + GDGIF'}))
                tag = [tag '_fs' num2str(fs,8) '_pyr' data.pyramid.Value];
                if strcmp(method, 'Handheld Phase (RGOMP)')
                    tag = [tag '_roi' strrep(sprintf('%g-', data.roiPosition), '.', 'p')];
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
            drawnow limitrate nocallbacks;
            etapa = beginProcessingEvaluation(2, method, data.inputPath, ...
                parameterSummary(2, data));
            try
                progressFcn = @(fraction, message) ...
                    reportProcessingProgress(2, progress, fraction, message);
                [source,releaseISO] = processingInput(2,tempFolder,progress); %#ok<ASGLU>
                bytes=[];
                switch method
                    case {'Phase-Based (original)', 'Phase-Based + Guided Filter', 'Phase-Based + GDGIF'}
                        filterFunction = str2func(data.filter.Value);
                        [generatedName,bytes] = phaseAmplify(source, alpha, ...
                            lowHz, highHz, fs, tempFolder, ...
                            'sigma', sigma, ...
                            'pyrType', data.pyramid.Value, ...
                            'temporalFilter', filterFunction, ...
                            'guidedRadius', guidedRadius, 'guidedEpsilon', guidedEpsilon, ...
                            'gdgifRadius', gdgifRadius, 'gdgifMu', gdgifMu, ...
                            'MemoriaMB',cuotaRGB(data), ...
                            'progressFcn', progressFcn, 'Etapa', etapa);
                        generatedPath = fullfile(tempFolder, generatedName);
                        etapa('Escritura');
                        moveProcessedFile(generatedPath, outputPath);
                    case 'Bilateral Video Magnification Filter'
                        bilateralVideoMagnification(source, outputPath, ...
                            alpha, (lowHz+highHz)/2, fs, methodValue, ...
                            'PyramidType', data.pyramid.Value, ...
                            'ProgressFcn', progressFcn, 'Etapa', etapa);
                    case 'Jerk-Aware Acceleration'
                        jerkAwareVideoAccelerationMagnification( ...
                            source, outputPath, alpha, ...
                            (lowHz+highHz)/2, fs, methodValue, ...
                            'PyramidType', data.pyramid.Value, ...
                            'ProgressFcn', progressFcn, 'Etapa', etapa);
                    case 'Handheld Phase (RGOMP)'
                        handheldPhaseMagnification(source, outputPath, ...
                            alpha, lowHz, highHz, fs, data.roiPosition, ...
                            'PyramidType', data.pyramid.Value, ...
                            'Beta', 1, ...
                            'BackgroundRetention', methodValue, ...
                            'MaxAtoms', maxAtoms, ...
                            'ProgressFcn', progressFcn, 'Etapa', etapa);
                end
                elapsed = completeProcessingEvaluation(2,outputPath,bytes);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(2, data.inputPath, outputPath, tempFolder, stem, tag, elapsed);
            uialert(fig, 'Vista previa lista. Pulse Guardar video para conservar el resultado.', ...
                'Phase-Based finalizado', 'Icon', 'success');
        catch exception
            reportFailure('Error al ejecutar Phase-Based EVM', exception);
        end
    end

    function runRiesz(~, ~)
        if busy, return; end
        configurar_vm('Riesz');
        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>
        data = tabData{3};
        try
            validateVideo(data.inputPath);
            captureFs = fieldValue(data.fs, 'fs de captura');
            if captureFs<=0, error('GUI:Fs', 'fs de captura debe ser positiva.'); end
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

            if strcmp(data.mode.Value,'Color')
                runColor(3,'Riesz',data);
                return
            end
            tag = resultTag(data, 'Riesz');
            [guidedRadius,guidedEpsilon] = activeGuidedOptions(data);
            [~, stem] = fileparts(data.inputPath);
            clearProcessedPreview(3);
            tempFolder = createTemporaryOutputFolder(previewRoot);
            outputPath = fullfile(tempFolder, 'preview.avi');
            tempOutput = fullfile(tempFolder, 'riesz_output.avi');
            progress = uiprogressdlg(fig, ...
                'Title', 'Procesando Riesz Pyramid', ...
                'Message', '0% - Preparando procesamiento', ...
                'Value', 0, 'Cancelable', 'off');
            drawnow limitrate nocallbacks;
            etapa = beginProcessingEvaluation(3, 'Riesz Pyramid', ...
                data.inputPath, parameterSummary(3, data));
            try
                [source,releaseISO] = processingInput(3,tempFolder,progress); %#ok<ASGLU>
                rieszMagnifyVideo(source, tempOutput, alpha, ...
                    lowHz, highHz, 'SamplingRate', fs, 'Sigma', data.sigma.Value, ...
                    'GuidedRadius', guidedRadius, 'GuidedEpsilon', guidedEpsilon, ...
                    'Overwrite', true, 'Verbose', false, 'Etapa', etapa, ...
                    'ProgressFcn', ...
                    @(fraction, message) reportProcessingProgress( ...
                    3, progress, fraction, message));
                etapa('Escritura');
                moveProcessedFile(tempOutput, outputPath);
                elapsed = completeProcessingEvaluation(3,outputPath,[]);
                updateProgress(progress, 1, 'Procesamiento terminado');
                close(progress);
            catch exception
                close(progress);
                removeTemporaryOutputFolder(tempFolder);
                rethrow(exception);
            end
            preparePreview(3, data.inputPath, outputPath, tempFolder, stem, tag, elapsed);
            uialert(fig, 'Vista previa lista. Pulse Guardar video para conservar el resultado.', ...
                'Riesz finalizado', 'Icon', 'success');
        catch exception
            reportFailure('Error al ejecutar Riesz Pyramid', exception);
        end
    end

    function runColor(index,family,data)
        channels = data.channel.Value;
        variant = [data.colorMethod.Value channels];
        [perfil,temporal]=temporalActivo(data);
        method = [family ' Color · ' temporal ' · ' channels];
        if strcmp(data.colorMethod.Value,'Guided'), method = [method ' + Guided Filter']; end
        parameters = struct('method',method,'mode','Color','channels',channels, ...
            'profile',perfil,'filter',temporal,'spatialReduction',4,'alpha',fieldValue(data.alpha,'Alpha'), ...
            'fs',fieldValue(data.fs,'Frecuencia de captura'),'implementation','AlgorritmoVM-1', ...
            'guidedEnabled',startsWith(variant,'Guided'));
        assert(parameters.alpha>=0,'La ganancia debe ser no negativa.');
        if strcmp(family,'EVM'), parameters.gaussianLevel = 3; end
        low = []; high = [];
        if ismember(variant,{'BVMFY','JerkAwareY'})
            parameters.targetHz = fieldValue(data.colorTarget,'Frecuencia objetivo');
            assert(parameters.targetHz>0 && parameters.targetHz<parameters.fs/2, ...
                'La frecuencia objetivo debe estar entre 0 y la mitad de fs.');
            if strcmp(variant,'BVMFY')
                parameters.filter = 'BVMF';
                parameters.epsilonY = fieldValue(data.epsilonY,'Umbral de luminancia');
                suffix = sprintf('BVMF_epsY%.12g',parameters.epsilonY);
            else
                parameters.filter = 'JerkAware';
                parameters.beta = fieldValue(data.colorBeta,'Beta');
                suffix = sprintf('JerkAware_beta%.12g',parameters.beta);
            end
            suffix = sprintf('%s_ft%.12g',suffix,parameters.targetHz);
        else
            low = fieldValue(data.low,'Corte inferior');
            high = fieldValue(data.high,'Corte superior');
            validateBand(low,high,parameters.fs);
            parameters.low = low;
            parameters.high = high;
            suffix = sprintf('%s_flow%.12g_fhigh%.12g',temporal,low,high);
            if parameters.guidedEnabled
                parameters.guidedRadius = fieldValue(data.guidedRadius,'Radio GF');
                parameters.guidedEpsilon = fieldValue(data.guidedEpsilon,'Epsilon GF');
                assert(parameters.guidedRadius>=1 && fix(parameters.guidedRadius)==parameters.guidedRadius ...
                    && parameters.guidedEpsilon>0,'El radio debe ser entero positivo y ε debe ser positivo.');
                parameters.guide = 'originalChannel';
                parameters.filteredSignal = 'channelIncrement';
                suffix = sprintf('GF2D_r%d_eps%.12g_%s',parameters.guidedRadius,parameters.guidedEpsilon,suffix);
            end
        end
        tag = sprintf('%s_Color%s_%s_alpha%.12g_fs%.12g',family,channels,suffix,parameters.alpha,parameters.fs);
        [~,stem] = fileparts(data.inputPath);
        clearProcessedPreview(index);
        progress = uiprogressdlg(fig,'Title',['Color · ' family], ...
            'Message',['Preparando canales ' channels],'Value',0);
        closeProgress = onCleanup(@() close(progress)); %#ok<NASGU>
        tempFolder = createTemporaryOutputFolder(previewRoot);
        outputPath = fullfile(tempFolder,'preview.avi');
        try
            registro = struct('Metodo',method,'Alpha',parameters.alpha,'Fs_Hz',parameters.fs, ...
                'FiltroTemporal',parameters.filter,'Canales',channels,'ReduccionEspacial',4);
            registro.PerfilTemporal=perfil;
            parameters.MemoriaMB=cuotaRGB(data);
            registro.MemoriaRGB=data.memoria.Value;
            if ~strcmp(perfil,'Propio')
                registro.f_low_Hz = low;
                registro.f_high_Hz = high;
            end
            for name = {'guidedRadius','guidedEpsilon','targetHz','epsilonY','beta','gaussianLevel'}
                if isfield(parameters,name{1}), registro.(name{1}) = parameters.(name{1}); end
            end
            etapa = beginProcessingEvaluation(index,parameters.method,data.inputPath,jsonencode(registro));
            [source,releaseISO] = processingInput(index,tempFolder,progress); %#ok<ASGLU>
            bytes=magnificarColorPiramide(family,source,outputPath,parameters.alpha, ...
                low,high,parameters.fs, ...
                @(fraction,message) reportProcessingProgress(index,progress,fraction,message),parameters,etapa);
            elapsed = completeProcessingEvaluation(index,outputPath,bytes);
            parameters=rmfield(parameters,'MemoriaMB');
        catch exception
            removeTemporaryOutputFolder(tempFolder);
            rethrow(exception);
        end
        preparePreview(index,data.inputPath,outputPath,tempFolder,stem,tag,elapsed,parameters);
    end

    function exportProcessedVideo(index)
        if busy, return; end
        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>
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
            % La calidad se mide con ROI y senal con signo en el evaluador dedicado.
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
            vmmGuardarVideo(destino,data.inputPath,data.outputPath,stagedPath, ...
                data.resultTag,data.resultParameters,data.evaluation, ...
                @(fraction, message) updateProgress(progress, fraction, message));
            data.statusLabel.Text = ['Guardado: ' destino];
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
        [~,temporal]=temporalActivo(data);
        tag = algorithm;
        if isfield(data,'guidedEnabled') && data.guidedEnabled.Value
            tag = sprintf('%s_GF2D_r%d_eps%.12g',tag,data.guidedRadius.Value,data.guidedEpsilon.Value);
        end
        tag = [tag '_alpha' num2str(data.alpha.Value, 12)];
        if strcmp(algorithm, 'EVM') && strcmp(temporal, 'IIR')
            tag = [tag '_r1' num2str(data.r1.Value, 12) ...
                '_r2' num2str(data.r2.Value, 12) '_fs' num2str(data.fs.Value, 12)];
        else
            tag = [tag '_flow' num2str(data.low.Value, 12) ...
                '_fhigh' num2str(data.high.Value, 12) '_fs' num2str(data.fs.Value, 12)];
        end
        if ~strcmp(algorithm,'Riesz')
            tag = [tag '_filter' temporal];
        end
        if strcmp(algorithm, 'EVM')
            tag = [tag '_lambda' num2str(data.lambda.Value, 12) ...
                '_chroma' num2str(data.chroma.Value, 12)];
        elseif strcmp(algorithm, 'PVM')
            tag = [tag '_pyr' data.pyramid.Value '_sigma' num2str(data.sigma.Value, 12) '_ori' num2str(4 + 4*~strcmp(data.pyramid.Value, 'octave'))];
        elseif strcmp(algorithm, 'Riesz')
            tag=[tag '_filterButterworth_order1_sigma' num2str(data.sigma.Value,12) '_levelsAll'];
        end
    end

    function preparePreview(index, inputPath, outputPath, tempFolder, stem, tag, elapsed, parameters)
        stopPreview(index);
        data = tabData{index};
        data.outputPath = outputPath;
        data.tempFolder = tempFolder;
        data.resultStem = stem;
        data.resultTag = tag;
        if nargin < 8, parameters = snapshotParameters(data); end
        opciones=jsondecode(data.evaluation.parameters);
        if isfield(opciones,'denoise')
            parameters.denoise = opciones.denoise;
            if strcmp(opciones.denoise.method,'Jin2025-adapted')
                data.resultTag = ['Jin2025Adapt_' tag];
                metodoISO = 'Video · Jin (2025) adaptado';
            elseif strcmp(opciones.denoise.method,'HM-ACWMF')
                data.resultTag = ['Rabie2004_' tag];
                metodoISO = 'Rabie (2004)';
            else
                data.resultTag = sprintf('DenoiseISO%d_%s',opciones.denoise.sigmaRGB8,tag);
                metodoISO = sprintf('Wiener σ=%g',opciones.denoise.sigmaRGB8);
            end
        end
        parameters.MemoriaRGB=opciones.MemoriaRGB;
        parameters.EjecucionRGB=opciones.EjecucionRGB;
        data.resultParameters = parameters;
        data.outputPanel.Title = ['Video procesado · ' data.evaluation.algorithm];
        if isfield(opciones,'denoise')
            data.outputPanel.Title = [data.outputPanel.Title ' · Reducción de ruido ISO · ' metodoISO];
        end
        data.processingSeconds = elapsed;
        e = data.evaluation;
        data.statusLabel.Text = sprintf('%.2f s | %.1f FPS | R=%.2f | %s | %s | Guardar para registrar.', ...
            elapsed,e.fpsProcessing,e.processingRatio,e.operationalClass,opciones.EjecucionRGB);
        data.playButton.Enable = 'on';
        data.exportButton.Enable = 'on';
        tabData{index} = data;
        setPlaybackStatus(index,false);
        data.reproductor.cargar({inputPath,outputPath},[e.inputFrameCount e.frameCount]);
    end

    function clearProcessedPreview(index)
        tabData{index}.reproductor.quitarSalida();
        data = tabData{index};
        if ~isempty(data.tempFolder)
            removeTemporaryOutputFolder(data.tempFolder);
        end
        data.tempFolder = '';
        data.resultStem = '';
        data.resultTag = '';
        data.outputPath = '';
        data.outputPanel.Title = 'Video procesado';
        data.statusLabel.Text = 'Sin resultado procesado para esta entrada.';
        data.evaluation = [];
        data.playButton.Enable = 'off';
        data.exportButton.Enable = 'off';
        cla(data.outputAxes);
        data.outputAxes.Visible = 'off';
        tabData{index} = data;
    end

    function ampliar(index)
        if busy, return; end
        data=tabData{index};
        videos={data.inputAxes};
        if ~isempty(data.outputPath), videos{2}=data.outputAxes; end
        vmmVistaVideos(fig,mainGrid,videos,{data.playButton,data.reproductor.panel});
    end

    function setPlaybackStatus(index, playing)
        if isempty(tabData{index}), return; end
        data = tabData{index};
        if playing
            data.playbackLamp.Color = [0.1 0.75 0.2];
            data.playbackLabel.Text = 'Reproduciendo';
            data.playButton.Text = 'Pausar';
        else
            data.playbackLamp.Color = [0.8 0.1 0.1];
            data.playbackLabel.Text = 'En pausa';
            if isempty(data.outputPath)
                data.playButton.Text='Reproducir original';
            else
                data.playButton.Text='Reproducir ambos videos';
            end
        end
    end

    function detenerOtros(index)
        for j=1:numel(tabData)
            if j~=index, stopPreview(j); end
        end
    end

    function stopPreview(index)
        if ~isempty(tabData{index}), tabData{index}.reproductor.liberar(); end
    end

    function liberarVentana(~,~)
        detenerOtros(0);
        removeTemporaryOutputFolder(previewRoot);
    end

    function closeApplication(~, ~)
        if busy
            uialert(fig, 'Espere a que termine el procesamiento o guardado.', 'Operacion en curso');
            return;
        end
        delete(fig);
    end


    function openComparison(~, ~)
        if busy, return; end
        detenerOtros(0);
        gui_comparacion_vm('on');
    end

    function openEvaluator(~, ~)
        if busy, return; end
        gui_evaluacion_videos();
    end

    function values = snapshotParameters(data)
        fields = {'alpha','fs','low','high','filter','lambda','chroma','r1','r2', ...
            'method','pyramid','sigma','methodParameter','maxAtoms','gdgifRadius','gdgifMu'};
        values = struct;
        for k=1:numel(fields)
            if isfield(data, fields{k}), values.(fields{k}) = data.(fields{k}).Value; end
        end
        values.ROI = data.roiPosition;
        [values.profile,values.filter]=temporalActivo(data);
        values.mode='Movimiento';
        if isfield(values,'r1')
            if strcmp(values.filter,'IIR'), values=rmfield(values,{'low','high'});
            else, values=rmfield(values,{'r1','r2'}); end
        end
        values.implementation = 'AlgorritmoVM-1';
        if isfield(data,'guidedEnabled')
            values.guidedEnabled = data.guidedEnabled.Value;
        end
        if (isfield(values,'guidedEnabled') && values.guidedEnabled) || ...
                (isfield(values,'method') && strcmp(values.method,'Phase-Based + Guided Filter'))
            values.guidedRadius = data.guidedRadius.Value;
            values.guidedEpsilon = data.guidedEpsilon.Value;
            values.guide = 'originalLuma';
            values.filteredSignal = 'magnifiedLumaMinusOriginalLuma';
        end
        values.note = 'Incluye controles inactivos; resultTag identifica la variante ejecutada.';
    end

    function setBusy(value)
        if value
            detenerOtros(0);
            busyControls = findall(fig, '-property', 'Enable');
            busyEnables = cell(size(busyControls));
            for k=1:numel(busyControls)
                busyEnables{k} = busyControls(k).Enable;
                busyControls(k).Enable = 'off';
            end
            busy = true; fig.Pointer = 'watch';
        else
            for k=1:numel(busyControls)
                if isvalid(busyControls(k)), busyControls(k).Enable = busyEnables{k}; end
            end
            busy = false; fig.Pointer = 'arrow';
            for k=1:numel(tabData)
                data = tabData{k};
                if isempty(data), continue; end
                available = ~isempty(data.outputPath) && isfile(data.outputPath);
                data.playButton.Enable = visibilityText(isfile(data.inputPath));
                data.expandButton.Enable = data.playButton.Enable;
                setPlaybackStatus(k,false);
                data.reproductor.refrescar();
                if isfield(data,'evaluation') && ~isempty(data.evaluation) && data.evaluation.logged
                    available = false;
                end
                data.exportButton.Enable = visibilityText(available);
            end
        end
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

    function etapa = beginProcessingEvaluation(index, algorithm, inputPath, parameters)
        data = tabData{index};
        uuid = javaMethod('randomUUID', 'java.util.UUID');
        experimentId = char(uuid.toString());
        evaluation = struct( ...
            'id', experimentId, ...
            'algorithm', algorithm, ...
            'inputPath', inputPath, ...
            'parameters', parameters, ...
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
        [etapa,evaluation.finishStages,evaluation.sampleResources,evaluation.timerToken] = ...
            vmmCronometro();
        data.evaluation = evaluation;
        tabData{index} = data;
    end

    function [source,releaseISO] = processingInput(index,tempFolder,progress)
        data = tabData{index};
        source = data.inputPath;
        releaseISO = [];
        if ~data.denoise.Value, return; end
        % El reloj empieza en Otros. El motor conserva sus propias etapas.
        progress.Indeterminate = 'on';
        progress.Message = 'Reduciendo ruido ISO antes de magnificar...';
        [source,releaseISO,settings] = vmmPreprocesarISO(source,tempFolder, ...
            data.strength.Value,@(n) reportDenoiseProgress(index,progress,n));
        progress.Indeterminate = 'off';
        progress.Message = 'Iniciando magnificación...';
        options = jsondecode(data.evaluation.parameters);
        options.denoise = settings;
        data.evaluation.parameters = jsonencode(options);
        tabData{index} = data;
    end

    function reportDenoiseProgress(index,progress,n)
        sampleProcessingResources(index);
        progress.Message = sprintf('Reduciendo ruido ISO · cuadro %d',n);
        drawnow limitrate nocallbacks
    end

    function reportProcessingProgress(index, progress, fraction, message)
        sampleProcessingResources(index);
        updateProgress(progress, fraction, message);
    end

    function sampleProcessingResources(index)
        data = tabData{index};
        if isempty(data.evaluation)
            return;
        end
        if isfield(data.evaluation,'sampleResources')
            data.evaluation.sampleResources([],[]);
        end
    end

    function elapsed = completeProcessingEvaluation(index,outputPath,bytes)
        data = tabData{index};
        evaluation = data.evaluation;
        elapsed = toc(evaluation.timerToken);
        evaluation.processingSeconds = elapsed;
        [evaluation.stageSeconds,resources] = evaluation.finishStages(elapsed);
        evaluation = rmfield(evaluation,{'finishStages','sampleResources'});
        for campo=string(fieldnames(resources))'
            evaluation.(campo)=resources.(campo);
        end

        quality = measureVideoMetadata(evaluation.inputPath, outputPath);
        evaluation.frameCount = quality.outputFrameCount;
        evaluation.inputFrameCount = quality.inputFrameCount;
        parameterValues = jsondecode(evaluation.parameters);
        if isempty(bytes)
            parameterValues.EjecucionRGB=parameterValues.MemoriaRGB;
        else
            parameterValues.EjecucionRGB=vmModoRGB(bytes);
        end
        evaluation.parameters=jsonencode(parameterValues);
        evaluation.durationSeconds = quality.inputFrameCount / parameterValues.Fs_Hz;
        evaluation.fpsInput = parameterValues.Fs_Hz;
        evaluation.resolution = quality.resolution;
        evaluation.playbackFs = quality.fpsInput;
        if evaluation.processingSeconds > 0 && ...
                isfinite(evaluation.frameCount)
            evaluation.fpsProcessing = ...
                evaluation.frameCount/evaluation.processingSeconds;
        end
        notes = quality.observations;
        notes{end+1} = 'Calidad evaluada por separado con ROI y referencia ideal en el evaluador de videos.';
        if ~isfinite(evaluation.ramMaxMB)
            notes{end+1} = 'RAM no disponible mediante la API de proceso del sistema.';
        end
        if ~isfinite(evaluation.cpuAveragePercent)
            notes{end+1} = 'CPU no disponible mediante la API de proceso del sistema.';
        end
        notes{end+1} = ...
            'Sin referencia ideal, SNR, SSIM, RMSE de movimiento y errores de amplitud/frecuencia quedan como NaN.';
        notes{end+1} = ...
            'RAM residente en límites de etapa y avisos de progreso separados al menos 0.25 s de la última muestra. CPU acumulada del proceso.';
        [evaluation.processingRatio,evaluation.operationalClass] = ...
            vmmBatchClass(elapsed,evaluation.durationSeconds, ...
                evaluation.inputFrameCount,evaluation.frameCount);
        notes{end+1} = 'Duración de captura. Latencia por cuadro no medida.';
        if evaluation.frameCount ~= evaluation.inputFrameCount
            notes{end+1} = 'Revisar recuentos de entrada y salida.';
        end
        evaluation.observations = strjoin(notes, ' ');
        data.evaluation = evaluation;
        tabData{index} = data;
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

    function parameters = parameterSummary(index, data)
        [perfil,temporal]=temporalActivo(data);
        switch index
            case 1
                values = struct('Filtro', temporal, ...
                    'Alpha', data.alpha.Value, ...
                    'Lambda_c', data.lambda.Value, ...
                    'Croma', data.chroma.Value);
                if strcmp(temporal, 'IIR')
                    values.r1 = data.r1.Value;
                    values.r2 = data.r2.Value;
                    values.Fs_Hz = data.fs.Value;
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
                if any(strcmp(data.method.Value, {'Phase-Based (original)', 'Phase-Based + Guided Filter', 'Phase-Based + GDGIF'}))
                    values.FiltroTemporal = temporal;
                    values.Sigma = data.sigma.Value;
                    if strcmp(data.method.Value, 'Phase-Based + GDGIF')
                        values.GDGIF_Radius = data.gdgifRadius.Value; values.GDGIF_Mu = data.gdgifMu.Value;
                    end
                    if strcmp(data.method.Value, 'Phase-Based + Guided Filter')
                        values.GuidedRadius = data.guidedRadius.Value;
                        values.GuidedEpsilon = data.guidedEpsilon.Value;
                    end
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
                    'Sigma', data.sigma.Value, ...
                    'Levels', [], ...
                    'Overwrite', true, ...
                    'Verbose', false);
            otherwise
                error('GUI:UnknownAlgorithm', 'Algoritmo no reconocido.');
        end
        if isfield(data,'guidedEnabled') && data.guidedEnabled.Value
            values.GuidedRadius = data.guidedRadius.Value;
            values.GuidedEpsilon = data.guidedEpsilon.Value;
        end
        if strcmp(data.memoria.Visible,'on')
            values.MemoriaRGB=data.memoria.Value;
        else
            values.MemoriaRGB=data.memFija.Text;
        end
        values.PerfilTemporal=perfil;
        values.FiltroTemporal=temporal;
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
        csvPath = vmmGuardarRendimiento(evaluationFolder, evaluation, videoType);
    end

    function askToExportEvaluationExcel(csvPath)
        selection = uiconfirm(fig, ...
            '¿Desea actualizar también la copia Excel con todos los registros del CSV?', ...
            'Exportar evaluación a Excel', ...
            'Options', {'Sí', 'No'}, ...
            'DefaultOption', 'No', 'CancelOption', 'No');
        if strcmp(selection, 'Sí')
            vmmExportarExcel(csvPath);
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

function data = addColorControls(data,grid,evm)
    if evm
        data.colorTarget = addNumberField(grid,2,2,'Objetivo (Hz)',1.2);
        data.epsilonY = addNumberField(data.extraGrid,1,3,'ε de Y',0.05);
        data.epsilonY.Tooltip = 'Cambio de luminancia normalizada que reduce el peso a la mitad.';
        data.colorBeta = addNumberField(data.extraGrid,1,3,'β Jerk-Aware',0.1);
        for field = {data.colorTarget,data.colorBeta,data.epsilonY}
            field{1}.Limits = [0 Inf];
            field{1}.LowerLimitInclusive = 'off';
        end
    end
    data.colorMethod = uidropdown(data.extraGrid,'Items',{'Sin complemento','Guided Filter 2D'}, ...
        'ItemsData',{'Base','Guided'},'Value','Base','Visible','off','Tag','MetodoColor');
    data.colorMethod.Layout.Row=1;
    data.colorMethod.Layout.Column=1;
end

function mb=cuotaRGB(data)
    switch data.memoria.Value
        case 'Automática', mb=0;
        case 'Bloques · 4 MiB', mb=4;
        case 'Bloques · 16 MiB', mb=16;
        case 'En RAM', mb=Inf;
    end
end

function refreshTemporal(data)
    color = strcmp(data.mode.Value,'Color');
    setVisible(data.channel,color);
    data.colorMethod.Visible=visibilityText(color);
    if color
        names={'Sin complemento','Guided Filter 2D'};
        ids={'Base','Guided'};
        if isfield(data,'colorTarget') && strcmp(data.channel.Value,'Y')
            names=[names,{'Bilateral (BVMF)','Jerk-Aware'}];
            ids=[ids,{'BVMF','JerkAware'}];
        end
        if ~isequal(data.colorMethod.ItemsData,ids)
            previo=data.colorMethod.Value;
            data.colorMethod.ItemsData={};
            data.colorMethod.Items=names;
            data.colorMethod.ItemsData=ids;
            if ~ismember(previo,ids), previo='Base'; end
            data.colorMethod.Value=previo;
        end
    end
    [perfil,filtro]=temporalActivo(data);
    propio=strcmp(perfil,'Propio');
    ajustable=color || (~propio && (strcmp(filtro,'Ideal') || isfield(data,'method')));
    data.memoria.Visible=visibilityText(ajustable);
    data.memFija.Visible=visibilityText(~ajustable);
    if propio && ~color
        data.memFija.Text='RAM del complemento';
        data.memFija.Tooltip='Esta variante PVM utiliza su propia gestión de memoria.';
    else
        data.memFija.Text='Cuadro a cuadro';
        data.memFija.Tooltip='Se conserva el estado del filtro entre cuadros consecutivos.';
    end
    data.base.Text=data.base.UserData;
    if color
        data.base.Text='Color · adaptación';
    end
    seleccionable=~color && ~propio && isfield(data,'filter');
    if isfield(data,'filter')
        data.filter.Visible=visibilityText(seleccionable);
    end
    data.fixed.Visible=visibilityText(~seleccionable);
    if propio
        data.fixed.Text=['Propio del complemento · ' filtro];
    elseif color
        data.fixed.Text='Ideal · FFT';
    else
        data.fixed.Text=filtro;
    end
end

function [perfil,filtro]=temporalActivo(data)
    perfil='Referencia';
    color=strcmp(data.mode.Value,'Color');
    if color && ismember(data.colorMethod.Value,{'BVMF','JerkAware'})
        perfil='Propio'; filtro=data.colorMethod.Value;
    elseif ~color && isfield(data,'method') && ~startsWith(data.method.Value,'Phase-Based')
        perfil='Propio';
        if startsWith(data.method.Value,'Bilateral'), filtro='BVMF'; else, filtro='JerkAware'; end
    elseif color
        filtro='Ideal';
    elseif isfield(data,'filter')
        filtro=data.filter.Value;
    else
        filtro='Butterworth pasabanda';
    end
end

function updateColorControls(data,color)
    variant = [data.colorMethod.Value data.channel.Value];
    if isfield(data,'colorTarget')
        bilateral = color && strcmp(variant,'BVMFY');
        jerk = color && strcmp(variant,'JerkAwareY');
        setVisible(data.colorTarget,bilateral || jerk);
        setVisible(data.epsilonY,bilateral);
        setVisible(data.colorBeta,jerk);
        setVisible(data.low,~(bilateral || jerk));
        setVisible(data.high,~(bilateral || jerk));
    end
    if color
        guided = startsWith(variant,'Guided');
        data.runButton.Text = 'Procesar color';
        switch variant
            case 'BVMFY'
                data.filterHint.Text = 'Brillo en el nivel gaussiano 3. El umbral ε de Y atenúa las variaciones grandes.';
            case 'JerkAwareY'
                data.filterHint.Text = 'Brillo en el nivel gaussiano 3. β regula la atenuación de cambios bruscos.';
            case 'GuidedIQ'
                data.filterHint.Text = 'Cada canal original de crominancia guía su propio incremento tras el filtrado temporal.';
            case 'GuidedY'
                data.filterHint.Text = 'La luminancia original guía el incremento de brillo tras el filtrado temporal.';
            case 'BaseY'
                data.filterHint.Text = 'Amplifica el brillo y conserva la crominancia.';
            otherwise
                data.filterHint.Text = 'Amplifica la crominancia I/Q y conserva la luminancia.';
        end
    else
        guided = data.guidedEnabled.Value;
    end
    setVisible(data.guidedRadius,guided);
    setVisible(data.guidedEpsilon,guided);
end

function data = addGuidedControls(data)
    grid = data.extraGrid;
    toggle = uicheckbox(grid, 'Text','Guided Filter 2D', 'Value',false, ...
        'FontWeight','bold','FontColor',[0.04 0.28 0.39], ...
        'Tooltip','Filtra el incremento de luminancia usando el cuadro original como guía.');
    toggle.Layout.Row = 1;
    toggle.Layout.Column = 1;
    radius = addNumberField(grid,1,3,'Radio GF (px)',4);
    radius.Limits = [1 Inf];
    radius.RoundFractionalValues = 'on';
    epsilon = addNumberField(grid,1,5,'ε GF',0.01);
    epsilon.Limits = [0 Inf];
    epsilon.LowerLimitInclusive = 'off';
    toggle.ValueChangedFcn = @(~,~) updateVisibility();
    updateVisibility();
    data.guidedEnabled = toggle;
    data.guidedRadius = radius;
    data.guidedEpsilon = epsilon;

    function updateVisibility()
        setVisible(radius,toggle.Value);
        setVisible(epsilon,toggle.Value);
    end
end

function [radius,epsilon] = activeGuidedOptions(data)
    radius = 0;
    epsilon = 0.01;
    if data.guidedEnabled.Value
        radius = fieldValue(data.guidedRadius,'Radio GF');
        epsilon = fieldValue(data.guidedEpsilon,'Epsilon GF');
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

    maxLength = max(60, 230 - numel(folder) - 5);
    baseName = [videoStem '_' algorithmTag];
    if numel(baseName) > maxLength
        baseName = [videoStem(1:min(16,numel(videoStem))) '_' algorithmTag];
        if numel(baseName) > maxLength, baseName = baseName(1:maxLength); end
    end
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
