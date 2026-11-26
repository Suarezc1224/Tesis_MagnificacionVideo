function medir_comparacion(videoIndices)
%MEDIR_COMPARACION Mediciones sobre AVI decodificados, sin alterar entradas.
% d equivalente: mejor traslacion de un perfil tanh de escala fija 0.8 px.
% Una RMSE elevada indica que ese d no describe una traslacion rigida.
root=fileparts(fileparts(mfilename('fullpath')));
if nargin<1, videoIndices=1:3; end
validateattributes(videoIndices,{'numeric'},{'vector','integer','>=',1,'<=',3});
out=fullfile(root,'Desarrollo');
if ~isfolder(fullfile(out,'datos')), mkdir(fullfile(out,'datos')); end
if ~isfolder(fullfile(out,'figuras')), mkdir(fullfile(out,'figuras')); end
sources={'video_barra_horizontal','video_rectangulo_vertical','video_circulo_brillo'};
titles={'Barra con traslacion horizontal','Rectangulo con traslacion vertical','Circulo con brillo variable'};
methods={'Entrada','EVM_Ideal','EVM_Butterworth','EVM_IIR','PVM_FIRWindowBP', ...
    'PVM_differenceOfButterworths','PVM_differenceOfIIR','Riesz_Butterworth', ...
    'EVM_control0','PVM_control0','Riesz_control0'};
labels={'Entrada','EVM Ideal','EVM BW','EVM IIR','PVM FIR','PVM BW','PVM IIR', ...
    'Riesz BW','EVM alpha0','PVM alpha0','Riesz alpha0'};
rows=struct([]); series=struct([]); nrow=0;
for v=reshape(videoIndices,1,[])
    firstRow=numel(rows)+1;
    for m=1:numel(methods)
        if m==1, path=fullfile(root,'Data',[sources{v} '.avi']);
        else, path=fullfile(out,'videos',sources{v},[methods{m} '.avi']); end
        if ~isfile(path), warning('Medicion:Ausente','No existe: %s',path); continue; end
        fprintf('MIDIENDO %s %s\n',sources{v},methods{m});
        s=readSignals(path,v,strcmp(methods{m},'EVM_Ideal'));
        keep=s.t>=2 & s.t<=8;
        assert(nnz(keep)>150,'Intervalo temporal comun insuficiente');
        fit=fitTemporal(s.t(keep),s.signal(keep));
        nrow=nrow+1;
        s.video=sources{v}; s.method=methods{m}; s.label=labels{m};
        if isempty(series), series=s; else, series(nrow)=s; end
        row=struct('video',string(sources{v}),'metodo',string(methods{m}), ...
            'etiqueta',string(labels{m}),'cuadros',s.frames,'fps',s.fps, ...
            'tiempo_inicial_s',s.t(1),'amplitud_2Hz',fit.amplitude, ...
            'ganancia_entrada',NaN,'frecuencia_Hz',fit.frequency, ...
            'fase_2Hz_grados',fit.phase,'rmse_temporal_2Hz',fit.rmse, ...
            'amplitud_4Hz',fit.harmonic4,'amplitud_6Hz',fit.harmonic6, ...
            'rmse_perfil_media',mean(s.spatialRMSE(keep),'omitnan'), ...
            'saturacion_fraccion',mean(s.saturation(keep),'omitnan'), ...
            'ancho_medio_px',mean(s.width(keep),'omitnan'), ...
            'ancho_amplitud_2Hz_px',NaN,'borde1_amplitud_2Hz_px',NaN, ...
            'borde2_amplitud_2Hz_px',NaN,'falso_mov_x_2Hz_px',NaN,'falso_mov_y_2Hz_px',NaN);
        if v<3
            row.ancho_amplitud_2Hz_px=amplitude2(s.t(keep),s.width(keep));
            row.borde1_amplitud_2Hz_px=amplitude2(s.t(keep),s.left(keep));
            row.borde2_amplitud_2Hz_px=amplitude2(s.t(keep),s.right(keep));
        else
            row.falso_mov_x_2Hz_px=amplitude2(s.t(keep),s.centroidX(keep));
            row.falso_mov_y_2Hz_px=amplitude2(s.t(keep),s.centroidY(keep));
        end
        if isempty(rows), rows=row; else, rows(nrow)=row; end
        % Checkpoint permits independent review before all videos finish.
        writetable(struct2table(rows),fullfile(out,'datos','metricas_parciales.csv'));
    end
    ids=firstRow:numel(rows);
    baseline=rows(firstRow).amplitud_2Hz;
    assert(rows(firstRow).metodo=="Entrada");
    for j=ids, rows(j).ganancia_entrada=rows(j).amplitud_2Hz/baseline; end
    makeFigures(series,rows,ids,v,titles{v},out);
end
metrics=struct2table(rows);
writetable(metrics,fullfile(out,'datos','metricas.csv'));
save(fullfile(out,'datos','series.mat'),'series','metrics','-v7.3');
writeTex(metrics,sources,titles,out,videoIndices);
fprintf('MEDICION COMPLETA: %d AVI\n',height(metrics));
end

function s=readSignals(path,video,isIdeal)
reader=VideoReader(path); fps=reader.FrameRate;
capacity=max(320,ceil(reader.Duration*fps)+5);
signal=nan(capacity,1); spatial=signal; saturation=signal; width=signal;
left=signal; right=signal; centroidX=signal; centroidY=signal;
q=(140:260)'; profiles=zeros(121,capacity); backgrounds=signal; contrasts=signal;
[xx,yy]=meshgrid(1:400); rr=hypot(xx-200,yy-200);
disk=rr<=15; bg=rr>=70 & rr<=90; centroidROI=rr<=60; fitROI=rr<=80;
mask=.5*(1+tanh((30-rr)/.8)); model=[ones(nnz(fitROI),1),mask(fitROI)];
optimization=optimset('Display','off','TolX',1e-6);
n=0;
while hasFrame(reader)
    frame=im2double(readFrame(reader)); n=n+1;
    if size(frame,3)==3, image=mean(frame,3); else, image=frame; end
    assert(isequal(size(image),[400 400]),'Dimensiones inesperadas');
    saturation(n)=nnz(image<=0 | image>=1)/numel(image);
    if video==1
        profile=mean(image(190:210,140:260),1)';
    elseif video==2
        profile=mean(image(140:260,190:210),2);
    else
        profile=mean(image(198:202,140:260),1)';
    end
    profiles(:,n)=profile;
    if video<3
        d=fminbnd(@(d) profileError(q,profile,d),-6,6,optimization);
        [err,beta]=profileError(q,profile,d);
        signal(n)=d; spatial(n)=sqrt(err); backgrounds(n)=beta(1); contrasts(n)=beta(2);
        threshold=beta(1)+beta(2)/2;
        left(n)=edgeCrossing(q,profile,threshold,180+d,1);
        right(n)=edgeCrossing(q,profile,threshold,220+d,-1);
        width(n)=right(n)-left(n);
    else
        b=mean(image(bg)); signal(n)=mean(image(disk))-b;
        beta=model\image(fitROI); residual=image(fitROI)-model*beta;
        spatial(n)=sqrt(mean(residual.^2)); backgrounds(n)=beta(1); contrasts(n)=beta(2);
        weights=max(image(centroidROI)-b,0);
        total=sum(weights);
        if total>eps
            centroidX(n)=sum((xx(centroidROI)-200).*weights)/total;
            centroidY(n)=sum((yy(centroidROI)-200).*weights)/total;
        end
    end
end
offset=double(isIdeal)/fps;
s=struct('path',path,'frames',n,'fps',fps,'t',(0:n-1)'/fps+offset, ...
    'signal',signal(1:n),'spatialRMSE',spatial(1:n),'saturation',saturation(1:n), ...
    'width',width(1:n),'left',left(1:n),'right',right(1:n), ...
    'centroidX',centroidX(1:n),'centroidY',centroidY(1:n), ...
    'q',q,'profiles',profiles(:,1:n),'background',backgrounds(1:n),'contrast',contrasts(1:n));
end

function [err,beta]=profileError(q,profile,d)
P=.5*(tanh((q-180-d)/.8)-tanh((q-220-d)/.8));
model=[ones(size(q)),P]; beta=model\profile;
residual=profile-model*beta; err=mean(residual.^2);
end

function edge=edgeCrossing(q,p,threshold,expected,direction)
z=p-threshold; candidates=find(z(1:end-1).*z(2:end)<=0 & direction*diff(p)>0);
candidates=candidates(abs(q(candidates)-expected)<10);
edge=NaN; if isempty(candidates), return; end
x=q(candidates)-z(candidates)./(z(candidates+1)-z(candidates));
[~,j]=min(abs(x-expected)); edge=x(j);
end

function fit=fitTemporal(t,y)
valid=isfinite(t)&isfinite(y); t=t(valid); y=y(valid);
design=temporalDesign(t,2); beta=design\y; r=y-design*beta;
grid=1.7:.002:2.3; errors=arrayfun(@(f) variableError(t,y,f),grid);
[~,j]=min(errors); lo=max(1.7,grid(j)-.003); hi=min(2.3,grid(j)+.003);
frequency=fminbnd(@(f) variableError(t,y,f),lo,hi,optimset('TolX',1e-7,'Display','off'));
harmonic=[ones(size(t)),t-mean(t),sin(4*pi*t),cos(4*pi*t), ...
    sin(8*pi*t),cos(8*pi*t),sin(12*pi*t),cos(12*pi*t)];
h=harmonic\y;
fit=struct('amplitude',hypot(beta(3),beta(4)),'phase',atan2d(beta(4),beta(3)), ...
    'frequency',frequency,'rmse',sqrt(mean(r.^2)), ...
    'harmonic4',hypot(h(5),h(6)),'harmonic6',hypot(h(7),h(8)));
end

function X=temporalDesign(t,f)
X=[ones(size(t)),t-mean(t),sin(2*pi*f*t),cos(2*pi*f*t)];
end

function err=variableError(t,y,f)
X=temporalDesign(t,f); r=y-X*(X\y); err=sum(r.^2);
end

function a=amplitude2(t,y)
valid=isfinite(t)&isfinite(y); t=t(valid); y=y(valid);
if numel(y)<20, a=NaN; return; end
beta=temporalDesign(t,2)\y; a=hypot(beta(3),beta(4));
end

function makeFigures(series,rows,ids,video,titleText,out)
colors=lines(8); active=ids(~contains([rows(ids).metodo],'control0'));
fig=figure('Visible','off','Color','w','Position',[80 80 1200 820]);
tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
for k=1:numel(active)
    j=active(k); s=series(j); keep=s.t>=2 & s.t<=4;
    plot(s.t(keep),s.signal(keep),'Color',colors(k,:),'LineWidth',1.1,'DisplayName',s.label);
end
grid on; xlabel('Tiempo de captura (s)');
if video<3, ylabel('Desplazamiento equivalente (px)'); else, ylabel('Contraste centro menos fondo'); end
title('Senal medida en la salida'); legend('Location','best','FontSize',7);
nexttile;
bar(categorical([rows(active).etiqueta],[rows(active).etiqueta]),[rows(active).ganancia_entrada]);
grid on; ylabel('A salida / A entrada a 2 Hz'); xtickangle(35); title('Ganancia medida');
nexttile; hold on;
for k=1:numel(active)
    j=active(k); s=series(j); [~,n]=min(abs(s.t-2.125));
    plot(s.q,s.profiles(:,n),'Color',colors(k,:),'LineWidth',1.1,'DisplayName',s.label);
end
grid on; xlabel('Coordenada espacial (px)'); ylabel('Intensidad [0,1]');
title('Perfil al mismo instante de captura, cercano a 2.125 s');
nexttile; hold on;
control=ids(contains([rows(ids).metodo],'control0'));
allControl=[ids(1),control]; c=lines(numel(allControl));
for k=1:numel(allControl)
    s=series(allControl(k)); [~,n]=min(abs(s.t-2.125));
    plot(s.q,s.profiles(:,n),'Color',c(k,:),'LineWidth',1.2,'DisplayName',s.label);
end
grid on; xlabel('Coordenada espacial (px)'); ylabel('Intensidad [0,1]');
title('Ejecuciones con alpha = 0'); legend('Location','best','FontSize',7);
sgtitle(titleText,'FontWeight','bold');
stem=fullfile(out,'figuras',sprintf('comparacion_video%d',video));
exportgraphics(fig,[stem '.png'],'Resolution',150);
exportgraphics(fig,[stem '.pdf'],'ContentType','vector'); close(fig);
end

function writeTex(T,sources,titles,out,videoIndices)
fid=fopen(fullfile(out,'resultados_medidos.tex'),'w','n','UTF-8');
cleanup=onCleanup(@()fclose(fid));
fprintf(fid,'%% Generado por medir_comparacion.m; datos/metricas.csv es la tabla completa.\n');
fprintf(fid,'\\subsection{Lectura de las tablas de mediciones}\n');
fprintf(fid,['Se ajusta cada senal entre 2 y 8 s de tiempo de captura. La amplitud y la fase se estiman a 2 Hz mediante minimos cuadrados con termino constante y tendencia lineal. ' ...
    'La frecuencia se estima independientemente por proyeccion variable entre 1.7 y 2.3 Hz. Las ganancias usan como denominador la amplitud medida de la entrada, no el valor nominal. ' ...
    'En EVM Ideal el primer cuadro de salida corresponde al segundo de la entrada; se usa el desplazamiento temporal $1/30$ s al alinear. ' ...
    'El desfase interno de la componente filtrada de EVM Ideal permanece en el resultado.\n\n']);
fprintf(fid,['En barra y rectangulo se estima el desplazamiento equivalente de un perfil $B_n+C_nP(q-d_n)$ con $B_n,C_n$ libres y escala de borde fija $0.8$ px. ' ...
    'La RMSE espacial se calcula respecto a ese perfil ajustado: si crece, la amplitud equivalente no demuestra una traslacion rigida. ' ...
    'En brillo se mide la media del disco central $r\\le15$ menos la media del anillo $70\\le r\\le90$; la RMSE espacial usa el modelo radial con fondo y contraste libres.\n\n']);
fprintf(fid,['Los controles ejecutan cada algoritmo con $\\alpha=0$. En PVM y Riesz esto elimina la fase anadida. ' ...
    'En EVM la regla de ganancia por nivel permite valores negativos cuando $\\lambda_\\ell<\\lambda_c$, aun con $\\alpha=0$; ' ...
    'por ello el control EVM no se interpreta automaticamente como reconstruccion espacial pura.\n\n']);
for v=reshape(videoIndices,1,[])
    S=T(T.video==string(sources{v}),:);
    fprintf(fid,'\\subsection{%s}\n',titles{v});
    if v<3, unit='px'; else, unit='intensidad'; end
    fprintf(fid,'\\begin{center}\\small\n\\begin{tabular}{lrrrrrr}\\hline\n');
    fprintf(fid,'%s\n',['Metodo & $A$ (' unit ') & Ganancia & $f$ (Hz) & Fase ($^\circ$) & RMSE esp. & $N$ \\ \hline']);
    for j=1:height(S)
        fprintf(fid,'%s & %.5f & %.3f & %.4f & %.2f & %.5f & %d \\\\\n', ...
            char(S.etiqueta(j)),S.amplitud_2Hz(j),S.ganancia_entrada(j),S.frecuencia_Hz(j), ...
            S.fase_2Hz_grados(j),S.rmse_perfil_media(j),S.cuadros(j));
    end
    fprintf(fid,'\\hline\\end{tabular}\\end{center}\n');
    fprintf(fid,'\\begin{figure}[htbp]\\centering\\includegraphics[width=\\textwidth]{figuras/comparacion_video%d.pdf}\\caption{%s. Perfiles y series medidos directamente en los AVI.}\\end{figure}\n',v,titles{v});
    if v<3
        fprintf(fid,'\\begin{center}\\small\\begin{tabular}{lrrrr}\\hline\n');
        fprintf(fid,'%s\n','Metodo & $A$ borde 1 (px) & $A$ borde 2 (px) & Ancho medio (px) & $A$ ancho (px) \\ \hline');
        for j=1:height(S)
            fprintf(fid,'%s & %.4f & %.4f & %.4f & %.4f \\\\\n',char(S.etiqueta(j)),S.borde1_amplitud_2Hz_px(j), ...
                S.borde2_amplitud_2Hz_px(j),S.ancho_medio_px(j),S.ancho_amplitud_2Hz_px(j));
        end
        fprintf(fid,'\\hline\\end{tabular}\\end{center}\n');
        fprintf(fid,'Los bordes se estiman por cruce interpolado del nivel medio del perfil ajustado. La comparacion de ambos bordes y del ancho complementa el ajuste de traslacion.\n');
    else
        fprintf(fid,'\\begin{center}\\small\\begin{tabular}{lrr}\\hline\n');
        fprintf(fid,'%s\n','Metodo & $A$ centroide $x$ (px) & $A$ centroide $y$ (px) \\ \hline');
        for j=1:height(S)
            fprintf(fid,'%s & %.6f & %.6f \\\\\n',char(S.etiqueta(j)),S.falso_mov_x_2Hz_px(j),S.falso_mov_y_2Hz_px(j));
        end
        fprintf(fid,'\\hline\\end{tabular}\\end{center}\n');
        fprintf(fid,'El centroide se calcula sobre $r\\le60$ tras sustraer el fondo y limitar pesos negativos a cero. Es un indicador de asimetria aparente; un centroide inmovil no excluye cambios simetricos de radio.\n');
    end
    fprintf(fid,'\\clearpage\n');
end
fprintf(fid,['La tabla CSV tambien conserva amplitudes a 4 y 6 Hz, RMSE temporal, fraccion de pixeles saturados y tasa de cuadros. ' ...
    'Las frecuencias ajustadas carecen de interpretacion de frecuencia dominante si la amplitud de la senal resulta comparable al error de cuantizacion o de reconstruccion.\n']);
end
