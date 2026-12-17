function [figures, descriptions, titles] = vmmPlotEvaluation(report, visibility)
%VMMPLOTEVALUATION Reusable scientific figures, independent of the GUI.
    if nargin<2, visibility='on'; end
    report=vmmPrepareVibrationReport(report);
    palette=[0.08 0.24 0.39;0.00 0.48 0.65;0.90 0.40 0.18; ...
        0.30 0.60 0.36;0.56 0.36 0.70;0.75 0.60 0.15];
    labels=[{'Original'};cellstr(report.summary.Video)];
    if ~isempty(report.referenceIndex), labels{end+1}='Referencia ideal'; end
    descriptions={ ...
        'Senal con signo: permite observar amplitud, continuidad y desfase sin rectificar el movimiento.', ...
        'Espectro unilateral con ventana Hann y amplitud normalizada: muestra selectividad y armonicos. Resolucion fs/N.', ...
        'Ganancia por ajuste sinusoidal a una frecuencia comun: compara amplificacion efectiva y desfase.', ...
        'Calidad frente a referencia IDEAL: RMSE de la senal, SNR de referencia y SSIM. NaN significa que falta referencia.', ...
        'Diagnostico del estimador: residuo espacial, saturacion y distorsion armonica. Ayuda a detectar amplificaciones poco fiables.', ...
        'Costo de procesamiento leido del JSON: tiempo, FPS, razon Tproceso/Tcaptura, RAM observada y CPU media. No demuestra latencia de tiempo real.', ...
        'Cortes espacio-tiempo: perfil medio de la ROI en cada cuadro, con la misma escala de intensidad para entrada y salida.', ...
        'Amplitud a la frecuencia comun y picos dominantes. La variacion porcentual usa el video original; no mide error frente a sensores ni identifica modos.', ...
        'PSD unilateral de Welch, con media/tendencia eliminadas y Hann periodica al 50 % de solapamiento. Unidades al cuadrado/Hz; resolucion fs/L.', ...
        'Espectrogramas de la misma PSD por segmento. Escala de color comun en dB re 1 unidad^2/Hz, con rango visual de 80 dB; no se normaliza cada video.'};
    names={'01_senales','02_espectros','03_ganancia_fase','04_referencia', ...
        '05_diagnostico','06_rendimiento','07_espacio_tiempo', ...
        '08_frecuencia_amplitud','09_psd_welch','10_espectrogramas'};
    titles={'Senales','Espectros FFT','Ganancia y fase','Referencia ideal', ...
        'Diagnostico','Rendimiento','Espacio-tiempo','Frecuencia y amplitud', ...
        'PSD Welch','Espectrogramas'};
    figures=gobjects(1,numel(names));
    for k=1:numel(names)
        figures(k)=figure('Name',names{k},'NumberTitle','off','Color','white', ...
            'Visible',visibility,'Position',[100 80 1100 650]);
        set(figures(k),'DefaultAxesFontName','Arial','DefaultAxesFontSize',11, ...
            'DefaultAxesColorOrder',palette);
    end
    limits=[0 1];
    if strcmp(report.options.Mode,'Intensity')
        measured='Intensidad';
    elseif ismember(report.options.Mode,{'X','Y'})
        measured=['Desplazamiento ' report.options.Mode];
    else
        measured=['Color · ' report.units];
        if strcmp(report.options.Mode,'GreenMinusRed'), limits=[-1 1]; end
        descriptions{1}=['Media por cuadro de ' report.units ' en la ROI seleccionada.'];
        descriptions{4}='RMSE y SNR de la señal de color frente a la referencia ideal. SSIM se calcula sobre luminancia.';
        descriptions{5}='Los extremos se miden en la luminancia del cuadro y la distorsión en la señal de color. El registro espacial no se aplica.';
        descriptions{7}=['Perfil medio de ' report.units ' dentro de la ROI en cada cuadro.'];
    end
    ax=axes(figures(1));
    plot(ax,report.time,report.signals,'LineWidth',1.2); grid(ax,'on');
    xlabel(ax,'Tiempo de captura (s)'); ylabel(ax,report.units);
    title(ax,[measured ' en una ROI comun']); legend(ax,labels,'Interpreter','none','Location','best');
    ax=axes(figures(2)); hold(ax,'on');
    for k=1:numel(report.metrics)
        plot(ax,report.metrics{k}.frequency,report.metrics{k}.spectrum,'LineWidth',1.2);
    end
    grid(ax,'on'); xlim(ax,[0 report.options.CaptureFs/2]);
    xlabel(ax,'Frecuencia de captura (Hz)'); ylabel(ax,['Amplitud (' report.units ')']);
    title(ax,sprintf('Espectro Hann; resolucion %.4g Hz',report.resolutionHz));
    legend(ax,labels,'Interpreter','none','Location','best');
    layout=tiledlayout(figures(3),2,1,'TileSpacing','compact');
    ax=nexttile(layout); bars(ax,report.summary.Gain,report.summary.Video,'Ganancia observada');
    if isfinite(report.options.TargetGain)
        yline(ax,report.options.TargetGain,'--','Objetivo','LineWidth',1.2);
    end
    ax=nexttile(layout); bars(ax,report.summary.PhaseDegrees,report.summary.Video,'Desfase respecto a entrada (grados)');
    layout=tiledlayout(figures(4),1,3,'TileSpacing','compact');
    ax=nexttile(layout); bars(ax,report.summary.RMSEReference,report.summary.Video,['RMSE (' report.units ')']);
    ax=nexttile(layout); bars(ax,report.summary.SNRReferenceDB,report.summary.Video,'SNR de referencia (dB)');
    ax=nexttile(layout); bars(ax,report.summary.SSIM,report.summary.Video,'SSIM con referencia ideal');
    layout=tiledlayout(figures(5),1,3,'TileSpacing','compact');
    ax=nexttile(layout); bars(ax,report.summary.RegistrationRMSE,report.summary.Video,'Residuo de registro (intensidad)');
    ax=nexttile(layout); bars(ax,report.summary.ClippedPercent,report.summary.Video,'Pixeles en extremos (%)');
    ax=nexttile(layout); bars(ax,report.summary.THDPercent,report.summary.Video,'Distorsion armonica 2f0 y 3f0 (%)');
    layout=tiledlayout(figures(6),2,3,'TileSpacing','compact');
    ax=nexttile(layout); bars(ax,report.summary.ProcessingSeconds,report.summary.Video,'Tiempo de procesamiento (s)');
    ax=nexttile(layout); bars(ax,report.summary.FPSProcessing,report.summary.Video,'Cuadros procesados / s');
    yline(ax,report.options.CaptureFs,'--','Captura');
    ax=nexttile(layout); bars(ax,report.summary.ProcessingRatio,report.summary.Video,'Tproceso / Tcaptura');
    yline(ax,1,'--','Presupuesto promedio');
    ax=nexttile(layout); bars(ax,report.summary.RAMPeakMB,report.summary.Video,'RAM máxima observada (MiB)');
    if ismember('RAMIncrementMiB',report.summary.Properties.VariableNames)
        ax=nexttile(layout); bars(ax,report.summary.RAMIncrementMiB,report.summary.Video,'Incremento RAM (MiB)');
        ax=nexttile(layout); bars(ax,report.summary.CPUPercent,report.summary.Video,'CPU media (%)');
    end
    layout=tiledlayout(figures(7),2,1,'TileSpacing','compact');
    for k=1:2
        ax=nexttile(layout);
        indices=round(report.time*report.options.CaptureFs)-report.offsets(k)+1;
        strip=report.series{k}.strip(:,indices);
        imagesc(ax,report.time,1:size(strip,1),strip,limits);
        axis(ax,'xy'); colormap(ax,gray(256)); colorbar(ax);
        xlabel(ax,'Tiempo de captura (s)'); ylabel(ax,'Posicion en ROI (px)');
        title(ax,labels{k},'Interpreter','none');
    end

    layout=tiledlayout(figures(8),2,2,'TileSpacing','compact');
    layout.OuterPosition=[0 0.11 1 0.88];
    amplitudes=cellfun(@(m)m.amplitude,report.metrics);
    frequencies=cellfun(@(m)m.frequencyHz,report.metrics);
    ax=nexttile(layout);
    bars(ax,amplitudes,labels,['Amplitud de ajuste (' report.units ')']);
    title(ax,sprintf('Ajuste comun a %.4g Hz',report.metrics{1}.fitFrequencyHz));
    ax=nexttile(layout);
    bars(ax,frequencies,labels,'Frecuencia dominante (Hz)');
    if isfinite(frequencies(1)), yline(ax,frequencies(1),'--','Original'); end
    ax=nexttile(layout,[1 2]);
    bars(ax,report.summary.FrequencyVariationPercent,report.summary.Video, ...
        'Variacion de frecuencia (%)');
    title(ax,'Referencia: frecuencia del video original');
    variations=report.summary.FrequencyVariationPercent;
    valid=find(isfinite(variations));
    if ~isempty(valid)
        upper=max(1,1.2*max(variations(valid)));
        ylim(ax,[0 upper]);
        for k=valid'
            text(ax,k,variations(k)+0.02*upper,sprintf('%.3f %%',variations(k)), ...
                'HorizontalAlignment','center','VerticalAlignment','bottom');
        end
    end

    spectral=report.spectra;
    densityUnits=['(' report.units ')^2/Hz'];
    ax=axes(figures(9));
    plot(ax,spectral.frequency,spectral.psd,'LineWidth',1.2); grid(ax,'on');
    xlim(ax,[0 report.options.CaptureFs/2]);
    xlabel(ax,'Frecuencia de captura (Hz)'); ylabel(ax,['PSD (' densityUnits ')']);
    title(ax,sprintf('Welch: L=%d, %d segmentos, resolucion %.4g Hz', ...
        spectral.segmentSamples,spectral.segmentCount,spectral.resolutionHz));
    legend(ax,labels,'Interpreter','none','Location','best');

    count=numel(labels);
    figures(10).Position(4)=max(650,min(1100,280*ceil(count/2)));
    layout=tiledlayout(figures(10),ceil(count/2),min(2,count),'TileSpacing','compact');
    layout.OuterPosition=[0 0.10 0.97 0.89];
    peak=max(spectral.power(:));
    if peak>0, upperDB=10*log10(peak); else, upperDB=0; end
    limits=[upperDB-80 upperDB];
    centers=report.time(1)+spectral.timeCenters;
    floorPower=max(realmin,10^(limits(1)/10));
    for k=1:count
        ax=nexttile(layout);
        densityDB=10*log10(max(spectral.power(:,:,k),floorPower));
        if numel(centers)==1
            % A minimum-length record has one segment; show its real extent.
            halfSpan=(spectral.segmentSamples-1)/(2*report.options.CaptureFs);
            imagesc(ax,centers+[-halfSpan halfSpan],spectral.frequency, ...
                [densityDB densityDB],limits);
        else
            imagesc(ax,centers,spectral.frequency,densityDB,limits);
        end
        axis(ax,'xy'); colormap(ax,parula(256));
        xlabel(ax,'Tiempo de captura (s)'); ylabel(ax,'Frecuencia (Hz)');
        title(ax,labels{k},'Interpreter','none');
    end
    scale=colorbar(ax); scale.Layout.Tile='east';
    scale.Label.String=['PSD (dB re 1 ' densityUnits ')'];
    for k=1:numel(figures)
        annotation(figures(k),'textbox',[0.02 0.005 0.96 0.045], ...
            'String',descriptions{k},'EdgeColor','none','FontSize',8, ...
            'Color',[0.3 0.35 0.4],'Interpreter','none');
    end
end

function bars(ax,values,labels,label)
    if all(isnan(values))
        axis(ax,'off');
        text(ax,0.5,0.5,'No disponible para este ensayo', ...
            'HorizontalAlignment','center','Units','normalized');
        title(ax,label); return;
    end
    if all(~isfinite(values))
        axis(ax,'off');
        text(ax,0.5,0.5,strjoin(compose('%s: %g',string(labels),values),newline), ...
            'HorizontalAlignment','center','Units','normalized','Interpreter','none');
        title(ax,label); return;
    end
    displayed=values;
    cap=1.15*max(1,max(abs(values(isfinite(values)))));
    displayed(isinf(values))=sign(values(isinf(values)))*cap;
    bar(ax,displayed,'FaceColor',[0.00 0.48 0.65]); grid(ax,'on');
    for k=find(isinf(values))'
        text(ax,k,displayed(k),sprintf('%g',values(k)), ...
            'HorizontalAlignment','center','VerticalAlignment','bottom');
    end
    ax.XTick=1:numel(values); ax.XTickLabel=cellstr(labels);
    ax.TickLabelInterpreter='none'; xtickangle(ax,25); ylabel(ax,label);
end
