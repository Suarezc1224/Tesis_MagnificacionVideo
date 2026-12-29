function app = gui_evaluacion_videos(visibility)
%GUI_EVALUACION_VIDEOS Objective video evaluation without learned models.
    if nargin<1, visibility='on'; end
    root=fileparts(mfilename('fullpath')); addpath(fullfile(root,'analisis'));
    original=''; outputs={}; reference=''; roi=[]; report=[]; plots=gobjects(0);
    cache=tempname; mkdir(cache); activeProgress=[]; busy=false; locked=[]; oldEnable={};
    screen=get(groot,'ScreenSize');
    window=[30 40 min(1380,screen(3)-70) min(850,screen(4)-100)];
    app=uifigure('Visible',visibility,'Name','AlgorritmoVM | Evaluacion de videos','Position',window, ...
        'Color',[0.95 0.97 0.99],'CloseRequestFcn',@closeApp);
    grid=uigridlayout(app,[2 2]); grid.RowHeight={66,'1x'}; grid.ColumnWidth={330,'1x'};
    grid.Padding=[16 12 16 12]; grid.RowSpacing=12; grid.ColumnSpacing=14;
    grid.BackgroundColor=[0.95 0.97 0.99];
    header=uipanel(grid,'BackgroundColor',[0.06 0.18 0.29],'BorderType','none');
    header.Layout.Column=[1 2];
    h=uigridlayout(header,[2 1]); h.RowHeight={28,20}; h.Padding=[14 7 14 4];
    h.BackgroundColor=[0.06 0.18 0.29];
    uilabel(h,'Text','Evaluacion objetiva de la magnificacion', ...
        'FontSize',21,'FontWeight','bold','FontColor',[1 1 1]);
    uilabel(h,'Text','ROI comun  /  tiempo de captura  /  senales con signo  /  referencia ideal opcional', ...
        'FontColor',[0.72 0.85 0.93],'FontSize',11);
    panel=uipanel(grid,'Title','1. Configurar el ensayo','FontWeight','bold','BackgroundColor','white');
    panel.Layout.Row=2; panel.Layout.Column=1;
    side=uigridlayout(panel,[2 1]); side.RowHeight={'1x',160}; side.Padding=[0 0 0 0];
    side.BackgroundColor=[1 1 1];
    controls=uigridlayout(side,[21 2]); controls.Scrollable='on';
    controls.BackgroundColor=[1 1 1];
    controls.ColumnWidth={146,'1x'}; controls.RowHeight=repmat({28},1,21);
    controls.Padding=[12 12 12 12]; controls.RowSpacing=7;
    button(1,'Seleccionar original',@selectOriginal);
    inputLabel=label(2,'Sin original'); inputLabel.FontSize=10;
    button(3,'Agregar salidas',@selectOutputs);
    outputLabel=label(4,'0 salidas');
    outputLabel.Layout.Column=1;
    reset=uibutton(controls,'Text','Vaciar salidas','ButtonPushedFcn',@clearOutputs);
    reset.Layout.Row=4; reset.Layout.Column=2;
    button(5,'Referencia ideal (opcional)',@selectReference);
    referenceLabel=label(6,'Sin referencia ideal'); referenceLabel.FontSize=10;
    button(7,'Quitar referencia',@(~,~)clearReference());
    button(8,'Seleccionar ROI',@selectROI);
    roiLabel=label(9,'ROI: todo el cuadro');
    fs=number(10,'Captura fs (Hz)',30);
    fs.Tooltip='Tasa real de adquisicion; puede diferir del FPS de un AVI a camara lenta.';
    modeLabel=uilabel(controls,'Text','Magnitud medida');
    modeLabel.Layout.Row=11; modeLabel.Layout.Column=1;
    mode=uidropdown(controls,'Items',{'Movimiento X','Movimiento Y','Intensidad', ...
        'Color · Rojo','Color · Verde','Color · Azul','Color · G − R'}, ...
        'ItemsData',{'X','Y','Intensity','Red','Green','Blue','GreenMinusRed'}, ...
        'Value','X','ValueChangedFcn',@changeMode,'Tag','MagnitudMedida');
    mode.Layout.Row=11; mode.Layout.Column=2;
    low=number(12,'Busqueda f1 (Hz)',0.5); high=number(13,'Busqueda f2 (Hz)',5);
    target=number(14,'f0 de ajuste (0 = auto)',0);
    target.Tooltip='Frecuencia comun de ajuste. Auto usa el pico de la entrada, sin elegir uno por cada salida.';
    gain=number(15,'Ganancia (0 = libre)',0);
    gain.Tooltip='Cociente deseado entre amplitud de salida y de entrada en la señal seleccionada.';
    shift=number(16,'Busqueda maxima (px)',6);
    scale=number(17,'Unidades por pixel',1);
    scale.Tooltip='Escala física por píxel, aplicable al desplazamiento en X o Y.';
    start=number(18,'Inicio captura (s)',0);
    finish=number(19,'Final (0 = comun)',0);
    ejemplos=fullfile(fileparts(fileparts(root)),'Reportes','PruebasVM','Ejemplos');
    if isfile(fullfile(ejemplos,'vmmCreateEvaluationDemo.m'))
        button(20,'Generar ensayo sintetico',@makeDemo);
    end
    button(21,'Abrir guia metodologica',@openGuide);
    actions=uigridlayout(side,[3 1]); actions.RowHeight={34,34,'1x'};
    actions.Padding=[12 6 12 8]; actions.BackgroundColor=[0.94 0.97 0.99];
    runButton=uibutton(actions,'Text','2. Analizar videos','ButtonPushedFcn',@analyze,'FontWeight','bold');
    runButton.BackgroundColor=[0.00 0.42 0.60]; runButton.FontColor=[1 1 1];
    exportButton=uibutton(actions,'Text','3. Exportar datos y graficas','ButtonPushedFcn',@exportReport,'FontWeight','bold');
    exportButton.Enable='off';
    status=uilabel(actions,'Text','Seleccione original y salidas.','WordWrap','on','FontSize',10);
    tabs=uitabgroup(grid); tabs.Layout.Row=2; tabs.Layout.Column=2;
    filesTab=uitab(tabs,'Title','Videos y ROI');
    filesGrid=uigridlayout(filesTab,[2 1]); filesGrid.RowHeight={'1x',160};
    preview=uiaxes(filesGrid); preview.XTick=[]; preview.YTick=[];
    fileTable=uitable(filesGrid,'Data',cell(0,2),'ColumnName',{'Salida','Desfase (cuadros)'}, ...
        'ColumnEditable',[false true],'CellEditCallback',@invalidate);
    summaryTab=uitab(tabs,'Title','Resultados'); summaryGrid=uigridlayout(summaryTab,[1 1]);
    summaryTable=uitable(summaryGrid);
    chartTab=uitab(tabs,'Title','Graficas'); chartGrid=uigridlayout(chartTab,[3 2]);
    chartGrid.RowHeight={34,'1x',54}; chartGrid.ColumnWidth={'1x',150};
    chart=uidropdown(chartGrid,'Items',{'Analice un ensayo'},'ValueChangedFcn',@showChart, ...
        'Enable','off','Tag','VMMEvaluationCharts');
    chart.Layout.Column=1;
    enlarge=uibutton(chartGrid,'Text','Ampliar grafica','ButtonPushedFcn',@enlargeChart,'Enable','off'); enlarge.Layout.Column=2;
    chartImage=uiimage(chartGrid,'ScaleMethod','fit'); chartImage.Layout.Row=2; chartImage.Layout.Column=[1 2];
    chartDescription=uilabel(chartGrid,'Text','Las graficas se habilitan despues del analisis.', ...
        'WordWrap','on','FontSize',11); chartDescription.Layout.Row=3; chartDescription.Layout.Column=[1 2];
    descriptions={}; chartFiles={};

    function control=button(row,text,callback)
        control=uibutton(controls,'Text',text,'ButtonPushedFcn',callback,'FontWeight','bold');
        control.Layout.Row=row; control.Layout.Column=[1 2];
    end
    function control=label(row,text)
        control=uilabel(controls,'Text',text,'WordWrap','on','FontColor',[0.23 0.32 0.41]);
        control.Layout.Row=row; control.Layout.Column=[1 2];
    end
    function control=number(row,text,value)
        caption=uilabel(controls,'Text',text); caption.Layout.Row=row; caption.Layout.Column=1;
        control=uieditfield(controls,'numeric','Value',value,'ValueChangedFcn',@invalidate);
        control.Layout.Row=row; control.Layout.Column=2;
    end
    function selectOriginal(~,~)
        if busy, return; end
        [name,folder]=uigetfile({'*.avi;*.mp4;*.mov;*.m4v','Videos'},'Video original');
        if isequal(name,0), return; end
        original=fullfile(folder,name); roi=[]; roiLabel.Text='ROI: todo el cuadro';
        reader=VideoReader(original); fs.Value=reader.FrameRate;
        low.Value=min(0.5,fs.Value/10); high.Value=min(5,fs.Value*0.45);
        image(preview,readFrame(reader)); axis(preview,'image');
        inputLabel.Text=name; invalidate();
    end
    function selectOutputs(~,~)
        if busy, return; end
        [names,folder]=uigetfile({'*.avi;*.mp4;*.mov;*.m4v','Videos'},'Salidas magnificadas','MultiSelect','on');
        if isequal(names,0), return; end
        if ischar(names), names={names}; end
        outputs=unique([outputs,cellfun(@(n)fullfile(folder,n),names,'UniformOutput',false)],'stable');
        fileTable.Data=[outputs(:),num2cell(zeros(numel(outputs),1))];
        outputLabel.Text=sprintf('%d salidas seleccionadas',numel(outputs)); invalidate();
    end
    function selectReference(~,~)
        if busy, return; end
        [name,folder]=uigetfile({'*.avi;*.mp4;*.mov;*.m4v','Videos'},'Salida IDEAL de referencia');
        if isequal(name,0), return; end
        reference=fullfile(folder,name); referenceLabel.Text=name; invalidate();
    end
    function clearReference()
        if busy, return; end
        reference=''; referenceLabel.Text='Sin referencia ideal'; invalidate();
    end
    function selectROI(~,~)
        if busy, return; end
        if isempty(original), uialert(app,'Seleccione el original.','ROI'); return; end
        reader=VideoReader(original);
        picker=figure('Name','ROI comun: doble clic para confirmar','NumberTitle','off');
        cleanup=onCleanup(@()deleteIfValid(picker)); %#ok<NASGU>
        ax=axes(picker); image(ax,readFrame(reader)); axis(ax,'image');
        rectangle=drawrectangle(ax,'Color',[0 0.7 0.9]); wait(rectangle);
        if ~isvalid(rectangle), return; end
        roi=round(rectangle.Position); roiLabel.Text=sprintf('ROI: [%d %d %d %d]',roi);
        invalidate();
    end
    function changeMode(~,~)
        if ismember(mode.Value,{'X','Y'})
            enabled='on';
        else
            enabled='off';
        end
        shift.Enable=enabled;
        scale.Enable=enabled;
        invalidate();
    end
    function invalidate(~,~)
        if busy, return; end
        report=[];
        if exist('exportButton','var') && isvalid(exportButton), exportButton.Enable='off'; end
        if exist('status','var') && isvalid(status), status.Text='Configuracion modificada. Analice para actualizar los resultados.'; end
        if exist('chart','var') && isvalid(chart)
            chart.Enable='off'; enlarge.Enable='off'; chartImage.ImageSource='';
            chartDescription.Text='Analice la configuracion actual para ver sus graficas.';
        end
    end
    function analyze(~,~)
        if busy, return; end
        if isempty(original) || isempty(outputs)
            uialert(app,'Seleccione el original y al menos una salida.','Faltan videos'); return;
        end
        lockApp(true);
        unlock=onCleanup(@()lockApp(false)); %#ok<NASGU>
        progress=uiprogressdlg(app,'Title','Evaluando videos','Indeterminate','on','Message','Preparando...');
        activeProgress=progress;
        cleanup=onCleanup(@()close(progress)); %#ok<NASGU>
        try
            options=struct('CaptureFs',fs.Value,'ROI',roi,'Mode',mode.Value, ...
                'BandHz',[low.Value high.Value],'TargetFrequencyHz',target.Value, ...
                'TargetGain',gain.Value,'MaxShift',shift.Value,'PixelScale',scale.Value, ...
                'StartSeconds',start.Value,'EndSeconds',finish.Value, ...
                'ReferenceFile',reference,'FrameOffsets',cell2mat(fileTable.Data(:,2))', ...
                'ProgressFcn',@progressMessage);
            if options.TargetFrequencyHz==0, options.TargetFrequencyHz=NaN; end
            if options.TargetGain==0, options.TargetGain=NaN; end
            if options.EndSeconds==0, options.EndSeconds=Inf; end
            report=vmmAnalyzeVideos(original,outputs,options);
            delete(plots(isgraphics(plots)));
            [plots,descriptions,chartTitles]=vmmPlotEvaluation(report,'off');
            chartFiles=cell(1,numel(plots));
            for k=1:numel(plots)
                chartFiles{k}=fullfile(cache,sprintf('grafica_%d.png',k));
                exportgraphics(plots(k),chartFiles{k},'Resolution',120);
            end
            chart.Items=chartTitles;
            chart.Value=chart.Items{1}; showChart();
            summaryTable.Data=report.summary;
            status.Text=sprintf('%d cuadros comunes. Resolucion %.4g Hz.\n%s', ...
                numel(report.time),report.resolutionHz,strjoin(report.warnings,newline));
            status.Tooltip=status.Text;
            exportButton.Enable='on'; tabs.SelectedTab=summaryTab;
        catch exception
            report=[]; status.Text='El analisis no se completo.';
            uialert(app,exception.message,'Error de evaluacion');
        end
    end
    function progressMessage(~,message)
        if ~isempty(activeProgress) && isvalid(activeProgress)
            activeProgress.Message=message; drawnow limitrate nocallbacks;
        end
    end
    function showChart(~,~)
        index=find(strcmp(chart.Items,chart.Value),1);
        if isempty(chartFiles) || isempty(index), return; end
        chartImage.ImageSource=chartFiles{index}; chartDescription.Text=descriptions{index};
    end
    function enlargeChart(~,~)
        index=find(strcmp(chart.Items,chart.Value),1);
        if ~isempty(plots) && ~isempty(index) && isgraphics(plots(index))
            plots(index).Visible='on'; figure(plots(index));
        end
    end
    function exportReport(~,~)
        if busy || isempty(report), return; end
        folder=uigetdir(fileparts(root),'Carpeta para exportar la evaluacion');
        if isequal(folder,0), return; end
        lockApp(true); unlock=onCleanup(@()lockApp(false)); %#ok<NASGU>
        try
            result=vmmExportEvaluation(report,folder);
            uialert(app,['Datos, graficas PNG/PDF y metodologia guardados en:' newline result], ...
                'Evaluacion exportada','Icon','success');
        catch exception, uialert(app,exception.message,'Error de exportacion'); end
    end
    function makeDemo(~,~)
        if busy, return; end
        folder=uigetdir(fileparts(root),'Guardar videos sinteticos de verificacion');
        if isequal(folder,0), return; end
        try
            rutaAnterior=path;
            restaurarRuta=onCleanup(@()path(rutaAnterior));
            addpath(ejemplos,'-begin');
            files=vmmCreateEvaluationDemo(folder);
            uialert(app,['Ensayo creado en:' newline files.folder newline ...
                'Use fs=30 Hz, eje X, f0=2 Hz y ganancia objetivo=5.'], ...
                'Ensayo sintetico','Icon','success');
        catch exception, uialert(app,exception.message,'Error'); end
    end
    function openGuide(~,~)
        guide=fullfile(fileparts(root),'README.md');
        if isfile(guide), edit(guide); end
    end
    function closeApp(~,~)
        if busy
            uialert(app,'Espere a que termine el analisis.','Evaluacion en curso'); return;
        end
        delete(plots(isgraphics(plots))); delete(app);
        if isfolder(cache), rmdir(cache,'s'); end
    end
    function clearOutputs(~,~)
        if busy, return; end
        outputs={}; fileTable.Data=cell(0,2); outputLabel.Text='0 salidas'; invalidate();
    end
    function lockApp(value)
        if value
            locked=findall(app,'-property','Enable'); oldEnable=cell(size(locked));
            for k=1:numel(locked), oldEnable{k}=locked(k).Enable; locked(k).Enable='off'; end
            busy=true; app.Pointer='watch';
        else
            for k=1:numel(locked)
                if isvalid(locked(k)), locked(k).Enable=oldEnable{k}; end
            end
            busy=false; app.Pointer='arrow';
            if isempty(report)
                exportButton.Enable='off'; chart.Enable='off'; enlarge.Enable='off';
            else
                exportButton.Enable='on'; chart.Enable='on'; enlarge.Enable='on';
            end
        end
    end
end

function deleteIfValid(handle)
    if isgraphics(handle), delete(handle); end
end
