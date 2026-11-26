function redibujar_etapas(indices,soloMapas)
%REDIBUJAR_ETAPAS Regenera figuras desde MAT existentes, sin leer los AVI.
% Los valores de fase se conservan en radianes: 0.0026 rad no son 2.6 rad.
% Las etiquetas explicitas evitan perder un exponente al exportar a PDF/PNG.
if nargin<1, indices=1:3; end
if nargin<2, soloMapas=false; end
validateattributes(indices,{'numeric'},{'vector','integer','>=',1,'<=',3});
base=fileparts(mfilename('fullpath')); figuras=fullfile(base,'figuras');
if ~isfolder(figuras), mkdir(figuras); end
for caso=indices(:)'
    archivo=fullfile(base,'datos',sprintf('etapas_pvm_video%d.mat',caso));
    D=load(archivo,'series','mapas','meta');
    series=D.series; mapas=D.mapas; meta=D.meta;
    [alto,ancho]=size(mapas.entrada); punto=meta.puntoOriginal;
    etiquetas=meta.etiquetasFiltros;
    fig=nuevaFigura(); cierre=onCleanup(@() close(fig));
    tl=tiledlayout(fig,3,2,'TileSpacing','compact','Padding','compact');
    campos={'entrada','amplitud','delta','filtrada','suavizada','banda_salida'};
    titulos={'Luminancia de entrada','Amplitud del coeficiente', ...
        'Fase relativa envuelta (rad)','FIR: fase filtrada (rad)', ...
        'FIR: fase suavizada (rad)','FIR: parte real de banda modificada'};
    for p=1:6
        ax=nexttile(tl); m=mapas.(campos{p});
        imagesc(ax,linspace(1,ancho,size(m,2)),linspace(1,alto,size(m,1)),m);
        axis(ax,'image'); cb=colorbar(ax); cb.FontSize=14;
        title(ax,titulos{p},'FontSize',16); hold(ax,'on');
        plot(ax,punto(1),punto(2),'rx','LineWidth',1.5);
        xlabel(ax,'x (px)'); ylabel(ax,'y (px)');
        formatoEjes(ax);
        % Mostrar el valor completo de cada tick, sin multiplicador externo.
        if isprop(cb,'Ruler') && isprop(cb.Ruler,'Exponent'), cb.Ruler.Exponent=0; end
        cb.Ticks=linspace(cb.Limits(1),cb.Limits(2),5);
        cb.TickLabels=compose('%.3g',cb.Ticks);
    end
    title(tl,sprintf('Video %d: banda %d, punto (%d,%d), t=%.3f s', ...
        caso,meta.bandaSeleccionada,punto(1),punto(2),meta.instanteMapa),'FontSize',18);
    guardar(fig,figuras,sprintf('etapas_pvm_video%d',caso)); clear cierre;
    if soloMapas, continue; end

    fig=nuevaFigura(); cierre=onCleanup(@() close(fig));
    tl=tiledlayout(fig,3,2,'TileSpacing','compact','Padding','compact');
    valores={series.amplitud,series.fase_absoluta,series.fase_envuelta, ...
        series.filtrada,series.suavizada,series.fase_anadida};
    titulos={'Amplitud del coeficiente','Fase absoluta (rad)', ...
        'Fase relativa envuelta (rad)','Fase filtrada (rad)', ...
        'Fase suavizada (rad)','Fase añadida: 15 x suavizada (rad)'};
    for p=1:6
        ax=nexttile(tl); plot(ax,series.tiempo,valores{p},'LineWidth',1.1);
        grid(ax,'on'); xlabel(ax,'Tiempo (s)'); title(ax,titulos{p},'FontSize',16);
        if p==1, ylabel(ax,'Amplitud'); else, ylabel(ax,'Fase (rad)'); end
        if p>=4, legend(ax,etiquetas,'Location','best','FontSize',14); end
        if p==3 && isfield(series,'fase_sin_cuantizar')
            hold(ax,'on'); plot(ax,series.tiempo,series.fase_sin_cuantizar,'--','LineWidth',1.1);
            yline(ax,0,':');
            legend(ax,{'AVI','Modelo sin cuantizar (single)','Ideal multiplicativo'}, ...
                'Location','best','FontSize',14);
        end
        formatoEjes(ax);
    end
    title(tl,sprintf('Video %d: trazas de fase reales, en radianes',caso),'FontSize',18);
    guardar(fig,figuras,sprintf('series_etapas_pvm_video%d',caso)); clear cierre;
    fprintf('REDIBUJADO video%d: fase maxima %.6g rad, sin multiplicador oculto.\n', ...
        caso,max(abs(series.fase_envuelta)));
end
end
function fig=nuevaFigura()
fig=figure('Visible','off','Color','w','Position',[30 30 1250 1200], ...
    'DefaultAxesFontSize',14,'DefaultTextFontSize',14);
end
function formatoEjes(ax)
ax.FontSize=14; ax.YAxis.Exponent=0; ax.XAxis.Exponent=0;
xtickformat(ax,'%.4g'); ytickformat(ax,'%.4g');
% Mantener etiquetas automaticas: el layout puede cambiar las posiciones
% de ticks al exportar. Fijar solo texto y dejar ticks automaticos los despareja.
ax.XTickLabelMode='auto'; ax.YTickLabelMode='auto';
end
function guardar(fig,carpeta,nombre)
exportgraphics(fig,fullfile(carpeta,[nombre '.png']),'Resolution',180);
exportgraphics(fig,fullfile(carpeta,[nombre '.pdf']),'ContentType','vector');
end
