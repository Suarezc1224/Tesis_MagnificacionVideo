function resultados = diagnosticar_filtros()
%DIAGNOSTICAR_FILTROS Diagnostico temporal de las implementaciones originales.
% No procesa videos ni modifica algoritmos. Ejecutar cuando termine el lote.
% H y G son predicciones de filtros o ajustes de una senal temporal sintetica,
% nunca ganancias geometricas medidas en los AVI.

carpeta = fileparts(mfilename('fullpath'));
raiz = fileparts(carpeta);
carpetaDatos = fullfile(carpeta, 'datos');
carpetaFiguras = fullfile(carpeta, 'figuras');
if ~isfolder(carpetaDatos), mkdir(carpetaDatos); end
if ~isfolder(carpetaFiguras), mkdir(carpetaFiguras); end

% Solo se agregan los directorios de los filtros: no se agrega Util/writeVideo.
rutaAnterior = path;
restaurarRuta = onCleanup(@() path(rutaAnterior)); %#ok<NASGU>
linear = fullfile(raiz, 'Tesis2', 'vidmag-master', 'Linear');
filtros = fullfile(raiz, 'Tesis2', 'vidmag-master', 'Filters');
addpath(linear);
addpath(filtros);
assert(strcmpi(which('ideal_bandpassing'), fullfile(linear, 'ideal_bandpassing.m')));
assert(strcmpi(which('FIRWindowBP'), fullfile(filtros, 'FIRWindowBP.m')));
assert(strcmpi(which('differenceOfButterworths'), fullfile(filtros, 'differenceOfButterworths.m')));
assert(strcmpi(which('differenceOfIIR'), fullfile(filtros, 'differenceOfIIR.m')));

fs = 30; f0 = 2; fl = 1; fh = 3; alpha = 15; N = 300;
n = (0:N-1)';
entrada = sin(2*pi*f0*n/fs);
entrada3 = reshape(entrada, 1, 1, N);

% PVM: se invocan las tres funciones reales, con los argumentos de la GUI.
salidaFIR = FIRWindowBP(entrada3, fl/fs, fh/fs);
salidaBW = differenceOfButterworths(entrada3, fl/fs, fh/fs);
salidaIIR = differenceOfIIR(entrada3, fl/fs, fh/fs);

% La diferencia IIR de EVM es la misma recurrencia, con r1=.4 y r2=.05.
salidaEVMIIR = differenceOfIIR(entrada3, 0.05, 0.4);
% EVM Butterworth y PVM Butterworth tienen aqui coeficientes equivalentes.
% Las variables de butter se denominan b,a para evitar la nomenclatura
% invertida low_a,low_b usada en las implementaciones originales.
[bl, al] = butter(1, fl/fs, 'low');
[bh, ah] = butter(1, fh/fs, 'low');
[bR, aR] = butter(1, [fl fh]/(fs/2), 'bandpass');
% Equivale a rieszTemporalFilter con estados iniciales nulos, sin acceder
% desde fuera al directorio privado de Riesz.
salidaRiesz = filter(bR, aR, entrada);

% EVM Ideal: el algoritmo construye N=290 muestras (cuadros 1..290),
% pero suma filtrada(1..289) a original(2..290). Reproducir ambos indices.
Ni = N-10;
ni = (0:Ni-1)';
entradaIdeal = sin(2*pi*f0*ni/fs);
filtradaIdeal = ideal_bandpassing(reshape(entradaIdeal,1,1,Ni), 3, fl, fh, fs);
filtradaIdeal = double(filtradaIdeal(:));
nSalidaIdeal = ni(2:end);
salidaIdeal = entradaIdeal(2:end) + alpha*filtradaIdeal(1:end-1);
HIdeal = ajustarFasor(filtradaIdeal, ni, f0, fs);
GIdeal = ajustarFasor(salidaIdeal, nSalidaIdeal, f0, fs);

% Control bilateral de la misma longitud finita, alineado (no es el codigo
% original ni reemplaza su filtro). Separa unilateralidad, finitud e indice.
filtradaBilateral = bilateralFinito(entradaIdeal, fl, fh, fs);
HBilateral = ajustarFasor(filtradaBilateral, ni, f0, fs);
GBilateral = ajustarFasor(entradaIdeal+alpha*filtradaBilateral, ni, f0, fs);

% Respuestas teoricas a 2 Hz, salvo la rama Ideal, que es finita/empirica.
omega0 = 2*pi*f0/fs;
HBW = respuestaPuntual(bh,ah,omega0) - respuestaPuntual(bl,al,omega0);
HIIR = respuestaIIR(omega0, 1/30, 3/30);
HEVMIIR = respuestaIIR(omega0, 0.05, 0.4);
HRiesz = respuestaPuntual(bR,aR,omega0);
% FIR circular: exactamente la secuencia de coeficientes usada por el codigo.
bFIR = fir1(N, [2*fl/fs 2*fh/fs]);
beta = ifftshift(bFIR(1:N));
HFIR = respuestaPuntual(beta,1,omega0);
assert(abs(HFIR-ajustarFasor(double(salidaFIR(:)),n,f0,fs)) < 1e-5, ...
    'El FIR real y su respuesta en el bin de 2 Hz no coinciden.');

metodos = ["EVM_Ideal_finito_N290_desfase1"; "EVM_Butterworth"; ...
    "EVM_IIR_r1_04_r2_005"; "PVM_FIR_circular_N300"; ...
    "PVM_differenceOfButterworths"; "PVM_differenceOfIIR"; ...
    "Riesz_Butterworth_pasobanda"; "Ideal_bilateral_unitario"; ...
    "Control_bilateral_finito_N290_alineado"];
etiquetas = {'EVM Ideal finito'; 'EVM Butterworth'; 'EVM IIR'; ...
    'PVM FIR circular'; 'PVM Butterworth'; 'PVM IIR'; 'Riesz'; ...
    'Ideal bilateral unitario'; 'Bilateral finito alineado'};
H = [HIdeal; HBW; HEVMIIR; HFIR; HBW; HIIR; HRiesz; 1; HBilateral];
G = 1+alpha*H;
G(1) = GIdeal; % no corresponde a 1+alpha*H por el desfase de una muestra
G(9) = GBilateral;
resultados = table(metodos, abs(H), angle(H)*180/pi, abs(G), angle(G)*180/pi, ...
    'VariableNames', {'Metodo','ModuloH','FaseH','ModuloG','FaseG'});
writetable(resultados, fullfile(carpetaDatos,'respuesta_filtros.csv'), 'Encoding','UTF-8');

% Curvas sobre los bins N300: la respuesta FIR circular se define en ellos.
f = (1:60)'*fs/N;
omega = 2*pi*f/fs;
curvaH = complex(zeros(numel(f),numel(metodos)));
curvaG = curvaH;
curvaH(:,2) = freqz(bh,ah,omega)-freqz(bl,al,omega);
curvaH(:,3) = respuestaIIR(omega,0.05,0.4);
curvaH(:,4) = freqz(beta,1,omega);
curvaH(:,5) = curvaH(:,2);
curvaH(:,6) = respuestaIIR(omega,1/30,3/30);
curvaH(:,7) = freqz(bR,aR,omega);
curvaH(:,8) = double(f > fl+1e-10 & f < fh-1e-10);
curvaG(:,2:8) = 1+alpha*curvaH(:,2:8);
for k = 1:numel(f)
    ei = sin(2*pi*f(k)*ni/fs);
    yi = ideal_bandpassing(reshape(ei,1,1,Ni),3,fl,fh,fs);
    yi = double(yi(:));
    curvaH(k,1) = ajustarFasor(yi,ni,f(k),fs);
    curvaG(k,1) = ajustarFasor(ei(2:end)+alpha*yi(1:end-1), ...
        ni(2:end),f(k),fs);
    yb = bilateralFinito(ei,fl,fh,fs);
    curvaH(k,9) = ajustarFasor(yb,ni,f(k),fs);
    curvaG(k,9) = ajustarFasor(ei+alpha*yb,ni,f(k),fs);
end

colores = lines(numel(metodos));
estilos = {'-','-','-','-','--','-','-',':','--'};
fig = figure('Visible','off','Color','w','Position',[40 40 1550 1050]);
cerrarFigura = onCleanup(@() close(fig));
tl = tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
valores = {abs(curvaH), angle(curvaH)*180/pi, abs(curvaG), angle(curvaG)*180/pi};
valores{2}(abs(curvaH)<1e-8) = NaN; % fase indefinida con modulo nulo
titulos = {'Magnitud del filtro H','Fase del filtro H', ...
    'Magnitud total G','Fase total G'};
ejesY = {'|H|','Fase (grados)','|G|','Fase (grados)'};
for p = 1:4
    ax = nexttile(tl);
    hold(ax,'on');
    for j = 1:numel(metodos)
        plot(ax,f,valores{p}(:,j),estilos{j},'Color',colores(j,:), ...
            'LineWidth',1.4,'DisplayName',etiquetas{j});
    end
    grid(ax,'on'); xlim(ax,[0.1 6]); xlabel(ax,'Frecuencia de prueba (Hz)');
    ylabel(ax,ejesY{p}); title(ax,titulos{p});
    xline(ax,f0,':','2 Hz','HandleVisibility','off');
    if p==1
        lg = legend(ax,'NumColumns',3,'Interpreter','none');
        lg.Layout.Tile = 'south';
    end
end
title(tl,{'Respuesta temporal: parametros indicados 1-3 Hz, Fs=30 Hz, alpha=15', ...
    'Ideal N290: ajuste finito; resto: respuesta del filtro. Curvas BW de EVM/PVM coinciden.'}, ...
    'Interpreter','none');
exportgraphics(fig,fullfile(carpetaFiguras,'respuesta_temporal.png'),'Resolution',180);
exportgraphics(fig,fullfile(carpetaFiguras,'respuesta_temporal.pdf'),'ContentType','vector');
clear cerrarFigura;

% Ejemplos reales de las etapas temporales, antes del procesamiento espacial.
serieFiltro = {filtradaIdeal(1:end-1), double(salidaBW(:)), ...
    double(salidaEVMIIR(:)), double(salidaFIR(:)), double(salidaBW(:)), ...
    double(salidaIIR(:)), double(salidaRiesz(:)), entrada};
serieEntrada = {entradaIdeal(2:end),entrada,entrada,entrada,entrada,entrada,entrada,entrada};
serieN = {nSalidaIdeal,n,n,n,n,n,n,n};
fig = figure('Visible','off','Color','w','Position',[40 40 1550 1600]);
cerrarFigura = onCleanup(@() close(fig));
tl = tiledlayout(fig,4,2,'TileSpacing','compact','Padding','compact');
for j = 1:8
    ax = nexttile(tl);
    tn = serieN{j}/fs;
    e = serieEntrada{j}; v = serieFiltro{j};
    plot(ax,tn,e,'Color',[.4 .4 .4],'LineWidth',1,'DisplayName','Entrada s[n]');
    hold(ax,'on');
    plot(ax,tn,v,'Color',[0 .35 .8],'LineWidth',1,'DisplayName','Filtrada v[n]');
    plot(ax,tn,e+alpha*v,'Color',[.85 .25 .05],'LineWidth',1.2, ...
        'DisplayName','Entrada + 15 filtrada');
    grid(ax,'on'); xlim(ax,[0 10]);
    xlabel(ax,'Tiempo de captura (s)'); ylabel(ax,'Amplitud temporal (normalizada)');
    title(ax,etiquetas{j},'Interpreter','none');
    if j==1
        lg = legend(ax,'NumColumns',3,'Interpreter','none');
        lg.Layout.Tile='south';
    end
end
title(tl,{'Etapas de una sinusoide de 2 Hz y amplitud uno', ...
    'Son senales temporales; multiplicar por 0.20 solo bajo el modelo ideal local de movimiento.'}, ...
    'Interpreter','none');
exportgraphics(fig,fullfile(carpetaFiguras,'etapas_senal.png'),'Resolution',180);
exportgraphics(fig,fullfile(carpetaFiguras,'etapas_senal.pdf'),'ContentType','vector');
clear cerrarFigura;

escribirTabla(fullfile(carpeta,'tablas_filtros.tex'),resultados,etiquetas);
disp(resultados);
fprintf('Diagnostico temporal guardado. No son ganancias medidas en los AVI.\n');
end

function H = respuestaIIR(omega, rl, rh)
z1 = exp(-1i*omega);
H = rh./(1-(1-rh)*z1) - rl./(1-(1-rl)*z1);
end

function H = respuestaPuntual(b,a,omega)
% freqz interpreta el tercer argumento escalar como cantidad de puntos.
% Pasar dos frecuencias evita esa ambiguedad y conservar la segunda.
respuesta = freqz(b,a,[0;omega]);
H = respuesta(2);
end

function h = ajustarFasor(senal,n,f,fs)
% Si y=a*sin(Omega*n)+b*cos(Omega*n)+c, H=a+i*b para entrada seno unidad.
omega = 2*pi*f/fs;
D = [ones(numel(n),1), sin(omega*n(:)), cos(omega*n(:))];
coef = D\double(senal(:));
h = coef(2)+1i*coef(3);
end

function y = bilateralFinito(x,fl,fh,fs)
N = numel(x);
freq = (0:N-1)'*fs/N;
freq(freq>fs/2) = freq(freq>fs/2)-fs;
mascara = abs(freq)>fl & abs(freq)<fh;
y = real(ifft(fft(x(:)).*mascara));
end

function escribirTabla(destino,T,etiquetas)
fid = fopen(destino,'w','n','UTF-8');
assert(fid~=-1,'No se pudo escribir la tabla LaTeX.');
cerrarArchivo = onCleanup(@() fclose(fid)); %#ok<NASGU>
lineas = { ...
    '% Generado por diagnosticar_filtros.m. Valores de filtro, no mediciones AVI.'; ...
    '\subsection{Diagnóstico numérico de las respuestas temporales}'; ...
    'Se aplica una sinusoide de 2 Hz de amplitud unidad; $f_s=30$ Hz, $\alpha=15$ y banda indicada 1--3 Hz. Los módulos de $G$ predicen la ganancia de una fase ideal local; no son amplitudes geométricas medidas en los videos.'; ...
    '\begin{table}[htbp]'; '\centering'; '\small'; ...
    '\begin{tabular}{lrrrr}'; '\hline'; ...
    'Método & $|H|$ & $\arg H\,(^\circ)$ & $|G|$ & $\arg G\,(^\circ)$ \\'; ...
    '\hline'};
fprintf(fid,'%s\n',lineas{:});
for j = 1:height(T)
    fila = sprintf('%s & %.6f & %.3f & %.6f & %.3f ',etiquetas{j}, ...
        T.ModuloH(j),T.FaseH(j),T.ModuloG(j),T.FaseG(j));
    fprintf(fid,'%s\n',[fila '\\']);
end
lineas = {'\hline'; '\end{tabular}'; ...
    '\caption{Respuestas calculadas de los filtros a 2 Hz. EVM Ideal y el control bilateral finito se estiman sobre registros de 290 muestras; las otras respuestas se calculan a partir de sus coeficientes.}'; ...
    '\end{table}'; ...
    'En las filas causales se usa $G=1+15H(e^{i2\pi(2/30)})$ en régimen estacionario. En EVM Ideal la ganancia $G$ se ajusta de forma independiente a la suma realmente implementada: la entrada de índice $n=1,\ldots,289$ se suma a la filtrada de índice $n-1$. Por eso no se sustituye esa suma finita por $1+15H$.'; ...
    'El control bilateral finito conserva ambos signos de frecuencia y alinea entrada y componente filtrada; permite separar el efecto de una FFT finita del efecto de la máscara unilateral y del desfase de índice del código original. El ideal bilateral unitario es una referencia matemática con $H(2\,\mathrm{Hz})=1$ y $G=16$.'; ...
    'El FIR de PVM es circular, depende de los 300 cuadros y se evalúa en sus bins de 0.1 Hz. Los filtros Butterworth e IIR son causales y presentan transitorios; no se filtra hacia atrás. La banda indicada 1--3 Hz produce cortes 0.5--1.5 Hz en Butterworth de EVM/PVM, mientras Riesz sí usa cortes 1--3 Hz. La opción IIR de PVM utiliza $r_l=1/30$ y $r_h=3/30$; EVM IIR utiliza $r_1=0.4$ y $r_2=0.05$.'; ...
    'La figura de etapas muestra las llamadas reales de PVM sobre una secuencia de tamaño $1\times1\times300$. EVM IIR usa la misma recurrencia con sus propios coeficientes, y la diferencia Butterworth de EVM coincide con la de PVM para estos parámetros. Riesz se reproduce con la ecuación estándar del mismo filtro y estados iniciales nulos. No se han aplicado en este diagnóstico pirámides, suavizado espacial, cuantización ni compresión de video.'};
fprintf(fid,'%s\n',lineas{:});
end
