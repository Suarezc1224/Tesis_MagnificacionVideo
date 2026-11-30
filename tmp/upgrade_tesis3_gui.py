from pathlib import Path
import shutil

root=Path('Tesis3')
for variant in ('Filtros','Evaluacion'):
    p=root/variant/'codigo/gui_magnification.m'
    backup=Path('tmp/tesis3_pre_ampliacion')/variant/'gui_magnification.m'
    backup.parent.mkdir(parents=True,exist_ok=True)
    if not backup.exists(): shutil.copy2(p,backup)
    s=p.read_text(encoding='utf-8')
    def replace(old,new,count=-1):
        global s
        if old not in s: raise RuntimeError(f'{variant}: missing {old[:100]}')
        s=s.replace(old,new,count)
    replace("    previewRoot = createTemporaryOutputFolder(tempdir);", "    busy = false; busyControls = []; busyEnables = {};\n    previewRoot = createTemporaryOutputFolder(tempdir);")
    replace("'Name', 'Magnificación de Video Euleriana - Universidad de Cuenca',",f"'Name', 'Tesis3 | {variant} | Magnificacion de video',")
    replace("mainGrid = uigridlayout(fig, [2 1]);", "mainGrid = uigridlayout(fig, [3 1]);")
    replace("mainGrid.RowHeight = {48, '1x'};", "mainGrid.RowHeight = {68, '1x', 30};")
    replace("mainGrid.Padding = [6 6 6 6];", "mainGrid.Padding = [14 12 14 10];")
    replace("headerGrid = uigridlayout(headerPanel, [1 2]);", "headerGrid = uigridlayout(headerPanel, [1 3]);")
    replace("headerGrid.ColumnWidth = {65, '1x'};", "headerGrid.ColumnWidth = {65, '1x', 170};")
    replace("'Text', 'Universidad de Cuenca - Magnificación de Video Euleriana',", "'Text', 'Laboratorio de magnificacion | EVM · Fase · Riesz',")
    replace("    tabs = uitabgroup(mainGrid);", """    uibutton(headerGrid, 'Text', 'Evaluar videos y graficas', ...
        'FontWeight', 'bold', 'ButtonPushedFcn', @openEvaluator);
    footer = uilabel(mainGrid, ...
        'Text', '1 Seleccione un video   /   2 Configure y procese   /   3 Revise y guarde', ...
        'FontColor', [0.25 0.34 0.43], 'FontSize', 11);
    footer.Layout.Row = 3;
    tabs = uitabgroup(mainGrid);""")
    replace("parameterHeight = 112;", "parameterHeight = 124;")
    replace("parameterHeight = 104;", "parameterHeight = 164;")
    replace("parameterHeight = 84;", "parameterHeight = 94;")
    replace("data.tabGrid.RowHeight = {30, parameterHeight, 30, '1x'};", "data.tabGrid.RowHeight = {38, parameterHeight, 38, '1x', 36};")
    replace("tabGrid = uigridlayout(tab, [4 1]);", "tabGrid = uigridlayout(tab, [5 1]);")
    replace("tabGrid.RowHeight = {30, 112, 30, '1x'};", "tabGrid.RowHeight = {38, 124, 38, '1x', 36};")
    replace("tabGrid.Padding = [6 6 6 6];", "tabGrid.Padding = [12 10 12 8];")
    replace("'Title', 'Parámetros',", "'Title', 'Configuracion del algoritmo y del muestreo',")
    replace("'Text', 'Guardar video',", "'Text', 'Guardar resultado', ...\n            'BackgroundColor', [0.10 0.48 0.36], 'FontColor', [1 1 1],")
    replace("        data = struct('inputPath', '', 'outputPath', '', ...", """        statusLabel = uilabel(tabGrid, 'Text', ...
            'Sin procesar. fs debe representar la captura, incluso en videos a camara lenta.', ...
            'WordWrap', 'on', 'FontColor', [0.25 0.34 0.43], 'FontSize', 11);
        statusLabel.Layout.Row = 5;
        data = struct('inputPath', '', 'outputPath', '', ...
            'statusLabel', statusLabel, 'processingSeconds', NaN, 'resultParameters', struct, ...""")
    replace("setVisible(data.fs, ~isIir);", "setVisible(data.fs, true);")
    replace("pGrid = uigridlayout(data.parameterPanel, [3 8]);", "pGrid = uigridlayout(data.parameterPanel, [4 8]);",2)
    # EVM uses three rows and an explanatory fourth row can remain free.
    replace("pGrid.RowHeight = {24, 24, 24};", "pGrid.RowHeight = {26, 26, 26, 24};")
    replace("{'Phase-Based (original)', 'Bilateral Video Magnification Filter',", "{'Phase-Based (original)', 'Phase-Based + GDGIF', 'Bilateral Video Magnification Filter',")
    replace("        data.method.ValueChangedFcn = @updatePhaseMethodControls;", """        data.gdgifRadius = addNumberField(pGrid, 4, 2, 'Radio GDGIF', 8);
        data.gdgifMu = addNumberField(pGrid, 4, 4, 'Mu GDGIF', 1e-4);
        gdgifHint = uilabel(pGrid, 'Text', ...
            'Extra clasico: filtra detalles por escala; conserve una corrida original de control.', ...
            'FontSize', 10, 'WordWrap', 'on');
        gdgifHint.Layout.Row = 4; gdgifHint.Layout.Column = [5 8];
        data.method.ValueChangedFcn = @updatePhaseMethodControls;""")
    replace("            isOriginal = strcmp(method, 'Phase-Based (original)');", "            isGdgif = strcmp(method, 'Phase-Based + GDGIF');\n            isOriginal = strcmp(method, 'Phase-Based (original)') || isGdgif;")
    replace("            setVisible(data.filter, isOriginal);", "            setVisible(data.gdgifRadius, isGdgif);\n            setVisible(data.gdgifMu, isGdgif);\n            gdgifHint.Visible = visibilityText(isGdgif);\n            setVisible(data.filter, isOriginal);")
    replace("                data.runButton.Text = 'Ejecutar Fase';", "                data.runButton.Text = 'Ejecutar Fase';\n                if isGdgif, data.runButton.Text = 'Fase + GDGIF'; end")
    replace("            if index == 3\n                tabData{index}.fs.Value = videoFps;\n            end", "            tabData{index}.fs.Value = videoFps;\n            tabData{index}.statusLabel.Text = sprintf('Reproduccion: %.4g fps. Verifique fs de captura antes de procesar.', videoFps);")
    for name in ('runEvm','runPhase','runRiesz'):
        replace(f'    function {name}(~, ~)\n', f"    function {name}(~, ~)\n        if busy, return; end\n        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>\n")
    replace("    function selectInputVideo(algorithmName)\n", "    function selectInputVideo(algorithmName)\n        if busy, return; end\n")
    replace("    function exportProcessedVideo(index)\n", "    function exportProcessedVideo(index)\n        if busy, return; end\n        setBusy(true); unlock = onCleanup(@() setBusy(false)); %#ok<NASGU>\n")
    replace("            drawnow;", "            drawnow limitrate nocallbacks;\n            processingClock = tic;")
    replace("                updateProgress(progress, 1, 'Procesamiento terminado');", "                elapsed = toc(processingClock);\n                updateProgress(progress, 1, 'Procesamiento terminado');")
    # Exclude evaluation/metadata decoding from the processing clock.
    if variant=='Evaluacion':
        for i in (1,2,3):
            replace(f'                completeProcessingEvaluation({i}, outputPath);',f'                elapsed = toc(processingClock);\n                completeProcessingEvaluation({i}, outputPath);')
        replace("                elapsed = toc(processingClock);\n                updateProgress(progress, 1, 'Procesamiento terminado');", "                updateProgress(progress, 1, 'Procesamiento terminado');")
    for i in (1,2,3):
        replace(f'preparePreview({i}, data.inputPath, outputPath, tempFolder, stem, tag);',f'preparePreview({i}, data.inputPath, outputPath, tempFolder, stem, tag, elapsed);')
    replace("            if strcmp(method, 'Phase-Based (original)')\n", "            if any(strcmp(method, {'Phase-Based (original)', 'Phase-Based + GDGIF'}))\n")
    replace("                tag = resultTag(data, 'PVM');", """                tag = resultTag(data, 'PVM');
                gdgifRadius = 0; gdgifMu = 1e-4;
                if strcmp(method, 'Phase-Based + GDGIF')
                    gdgifRadius = fieldValue(data.gdgifRadius, 'Radio GDGIF');
                    gdgifMu = fieldValue(data.gdgifMu, 'Mu GDGIF');
                    if gdgifRadius < 1 || gdgifRadius ~= fix(gdgifRadius) || gdgifMu <= 0
                        error('GUI:GDGIF', 'GDGIF requiere radio entero positivo y mu > 0.');
                    end
                    tag = [tag '_GDGIF_r' num2str(gdgifRadius) '_mu' num2str(gdgifMu)];
                end""")
    replace("                    case 'Phase-Based (original)'", "                    case {'Phase-Based (original)', 'Phase-Based + GDGIF'}")
    replace("                            'temporalFilter', filterFunction, ...", "                            'temporalFilter', filterFunction, ...\n                            'gdgifRadius', gdgifRadius, 'gdgifMu', gdgifMu, ...")
    anchor="            [~, stem] = fileparts(data.inputPath);\n            clearProcessedPreview(2);"
    replace(anchor,"""            if ~any(strcmp(method, {'Phase-Based (original)', 'Phase-Based + GDGIF'}))
                tag = [tag '_fs' num2str(fs,8) '_pyr' data.pyramid.Value];
                if strcmp(method, 'Handheld Phase (RGOMP)')
                    tag = [tag '_roi' strrep(sprintf('%g-', data.roiPosition), '.', 'p')];
                end
            end
"""+anchor)
    replace("num2str(reader.FrameRate, 12)", "num2str(data.fs.Value, 12)")
    replace(" '_ori4'];", " '_ori' num2str(4 + 4*~strcmp(data.pyramid.Value, 'octave'))];")
    replace("function preparePreview(index, inputPath, outputPath, tempFolder, stem, tag)", "function preparePreview(index, inputPath, outputPath, tempFolder, stem, tag, elapsed)")
    replace("        data.resultTag = tag;", "        data.resultTag = tag;\n        data.resultParameters = snapshotParameters(data);\n        data.processingSeconds = elapsed;\n        data.statusLabel.Text = sprintf('Vista previa lista | %.3f s | %s | Pulse Guardar resultado para conservarla.', elapsed, tag);")
    replace("        data.outputPath = '';", "        data.outputPath = '';\n        data.statusLabel.Text = 'Sin resultado procesado para esta entrada.';")
    replace("            moveProcessedFile(stagedPath, destino);", """            moveProcessedFile(stagedPath, destino);
            resources = struct;
            if isfield(data, 'evaluation') && ~isempty(data.evaluation), resources = data.evaluation; end
            vmmWriteResultMetadata(destino, data.inputPath, data.outputPath, ...
                data.resultParameters, data.processingSeconds, data.resultTag, resources);
            data.statusLabel.Text = ['Guardado: ' destino];""")
    replace("    function closeApplication(~, ~)\n", "    function closeApplication(~, ~)\n        if busy\n            uialert(fig, 'Espere a que termine el procesamiento o guardado.', 'Operacion en curso');\n            return;\n        end\n")
    if variant=='Evaluacion':
        start=s.index("            referencePath = '';\n",s.index('    function exportProcessedVideo'))
        end=s.index("            folders = {'EVM_results'",start)
        s=s[:start]+"            % La calidad se mide con ROI y senal con signo en el evaluador dedicado.\n"+s[end:]
        replace("values.Fs_Hz = reader.FrameRate;", "values.Fs_Hz = data.fs.Value;")
        replace("                if strcmp(data.method.Value, 'Phase-Based (original)')", "                if any(strcmp(data.method.Value, {'Phase-Based (original)', 'Phase-Based + GDGIF'}))")
        replace("                    values.Sigma = data.sigma.Value;", "                    values.Sigma = data.sigma.Value;\n                    if strcmp(data.method.Value, 'Phase-Based + GDGIF')\n                        values.GDGIF_Radius = data.gdgifRadius.Value; values.GDGIF_Mu = data.gdgifMu.Value;\n                    end")
        # Remove the old non-signed RMS proxy instead of exporting misleading frequencies.
        start=s.index('    function evaluation = evaluateAgainstReference(')
        end=s.index('    function verified = isRealTimeVerified',start)
        s=s[:start]+s[end:]
        start=s.index('    function grayFrame = toGraySingle(')
        end=s.index('    function parameters = parameterSummary',start)
        s=s[:start]+s[end:]
        replace("        evaluation.durationSeconds = quality.durationSeconds;", "        parameterValues = jsondecode(evaluation.parameters);\n        evaluation.durationSeconds = quality.inputFrameCount / parameterValues.Fs_Hz;")
        replace("        evaluation.resolution = quality.resolution;", "        evaluation.resolution = quality.resolution;\n        evaluation.observations = 'Calidad evaluada por separado con ROI y referencia ideal en evaluar_videos.';")
    insertion="""
    function openEvaluator(~, ~)
        if busy, return; end
        thesisRoot = fileparts(fileparts(projectRoot));
        addpath(thesisRoot); evaluar_videos();
    end

    function values = snapshotParameters(data)
        fields = {'alpha','fs','low','high','filter','lambda','chroma','r1','r2', ...
            'method','pyramid','sigma','methodParameter','maxAtoms','gdgifRadius','gdgifMu'};
        values = struct;
        for k=1:numel(fields)
            if isfield(data, fields{k}), values.(fields{k}) = data.(fields{k}).Value; end
        end
        values.ROI = data.roiPosition;
        values.implementation = 'Tesis3-2026.11';
        values.note = 'Incluye controles inactivos; resultTag identifica la variante ejecutada.';
    end

    function setBusy(value)
        if value
            for k=1:numel(previewTimers), stopPreview(k); end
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
                data.playButton.Enable = visibilityText(available);
                if isfield(data,'evaluation') && ~isempty(data.evaluation) && data.evaluation.logged
                    available = false;
                end
                data.exportButton.Enable = visibilityText(available);
            end
        end
    end

"""
    replace('    function reportFailure(titleText, exception)',insertion+'    function reportFailure(titleText, exception)')
    # Shorten only unusually long file names; the JSON retains every parameter.
    replace("    baseName = [videoStem '_' algorithmTag];", """    maxLength = max(60, 230 - numel(folder) - 5);
    baseName = [videoStem '_' algorithmTag];
    if numel(baseName) > maxLength
        baseName = [videoStem(1:min(16,numel(videoStem))) '_' algorithmTag];
        if numel(baseName) > maxLength, baseName = baseName(1:maxLength); end
    end""")
    p.write_text(s,encoding='utf-8')
print('GUI_UPGRADE_APPLIED')
