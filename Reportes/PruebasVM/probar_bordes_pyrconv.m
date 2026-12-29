function errores = probar_bordes_pyrconv()
%PROBAR_BORDES_PYRCONV Compara las dos bibliotecas locales con EVM original.
% Ejecutar desde Reportes/PruebasVM con los MEX de referencia disponibles.
% Filas por modo, columnas de reducción, expansión y suma con RES.
% La tercera dimensión separa EVM y PVM, en ese orden.
pruebas = fileparts(mfilename('fullpath'));
raiz = fullfile(fileparts(fileparts(pruebas)),'AlgorritmoVM');
original = fullfile(fileparts(raiz),'Algoritmos','EVM_Matlab','matlabPyrTools','MEX');
previo = pwd;
ruta = path;
restaurar = onCleanup(@() restaurarEntorno(previo,ruta));
modos = {'reflect1','reflect2','qreflect2','circular','repeat','zero','extend','dont-compute'};
tolerancia = 1e-9;
cd(fullfile(raiz,'EVM','matlabPyrTools'))
casos = entradas();
errores = zeros(numel(modos),3,2);
referencia = cell(numel(casos),numel(modos),2);

% No mezclar archivos .m del proyecto con los MEX del algoritmo original.
cd(original)
comprobarRuta(original,mexext);
for i = 1:numel(casos)
    for j = 1:numel(modos)
        [referencia{i,j,1},referencia{i,j,2}] = evaluar(casos{i},modos{j});
    end
end

cd(raiz)
addpath(fullfile(raiz,'interfaz_y_evaluacion'),'-begin')
familias = {'EVM','PVM'};
for k = 1:numel(familias)
    familia = familias{k};
    configurar_vm(familia);
    carpeta = fullfile(raiz,familia,'matlabPyrTools');
    comprobarRuta(carpeta,'m');
    assert(strcmpi(which('pyrConv'),fullfile(carpeta,'pyrConv.m')));
    for j = 1:numel(modos)
        for i = 1:numel(casos)
            [r,e,s] = evaluar(casos{i},modos{j});
            d = [diferencia(r,referencia{i,j,1}), diferencia(e,referencia{i,j,2}), ...
                 diferencia(s,casos{i}.base+referencia{i,j,2})];
            if any(~isfinite(d)) || any(d>tolerancia)
                fprintf('Fallo %s %s caso %d (reduccion, expansion, suma) %.4g %.4g %.4g\n', ...
                    familia,modos{j},i,d);
            end
            errores(j,:,k) = max(errores(j,:,k),d);
        end
        fprintf('%s %-12s %.4g %.4g %.4g\n',familia,modos{j},errores(j,:,k));
    end
    for m = [128 129]
        u = ones(m,m+32);
        [p,ind] = buildLpyr(u,'auto');
        assert(diferencia(reconLpyr(p,ind),u)<tolerancia);
        assert(diferencia(reconLpyr(p,ind,2:size(ind,1)-1),zeros(size(u)))<tolerancia);
        for nivel = 1:3
            baja = blurDn(u,nivel);
            assert(diferencia(baja,ones(size(baja)))<tolerancia);
        end
    end
end
assert(all(errores(:)<=tolerancia),'Diferencia con los MEX originales.');
fprintf('%d casos por modo, %d modos y %d bibliotecas. Maximo absoluto %.6g\n', ...
    numel(casos),numel(modos),numel(familias),max(errores(:)));
end

function casos = entradas()
% Filtro, paso, inicio. Los núcleos asimétricos detectan cambios de origen.
b = [1 4 6 4 1]'/16;
config = {
    b,                             [2 1], [1 1]
    b',                            [1 2], [1 1]
    b*b',                          [2 2], [1 1]
    [1 -2 4 3 -1]'/7,             [1 1], [1 1]
    [-2 1 3 4]/8,                  [1 2], [1 2]
    [1 -1]'/2,                     [2 1], [2 1]
    reshape(-4:4,3,3)/9,           [1 1], [1 1]
    reshape(-5:6,4,3)/12,          [2 3], [2 1]
    reshape(-9:10,5,4)/20,         [3 2], [1 2]
    reshape(-7:8,4,4)/16,          [2 2], [2 2]
    namedFilter('daub4'),          [2 1], [2 1]
    namedFilter('qmf9')',          [1 2], [1 1]
    };
% En la tercera geometría el filtro ocupa todo el eje, como puede
% ocurrir en el último nivel. El MEX completa los filtros pares.
casos = cell(1,3*size(config,1));
for k = 1:numel(casos)
    fila = ceil(k/3);
    filtro = config{fila,1};
    tamanos = [48 64; 49 65; 2*floor(size(filtro)/2)+1];
    tam = tamanos(1+mod(k-1,3),:);
    m = tam(1);
    n = tam(2);
    [x,y] = meshgrid(1:n,1:m);
    a = .2*x/n+.5*y/m+.3*cos(.31*x+.49*y);
    paso = config{fila,2};
    inicio = config{fila,3};
    % Muestrear directamente para que la expansión sea independiente de corrDn.
    z = a(inicio(1):paso(1):end,inicio(2):paso(2):end);
    casos{k} = struct('a',a,'z',z,'f',filtro,'paso',paso, ...
        'inicio',inicio,'base',.4+sin(.37*y-.19*x));
end
end

function [r,e,s] = evaluar(c,modo)
r = corrDn(c.a,c.f,modo,c.paso,c.inicio,size(c.a));
e = upConv(c.z,c.f,modo,c.paso,c.inicio,size(c.a));
if nargout>2
    % En las versiones locales la acumulación se devuelve por valor.
    s = upConv(c.z,c.f,modo,c.paso,c.inicio,size(c.a),c.base);
end
end

function d = diferencia(a,b)
assert(isequal(size(a),size(b)) && all(isfinite(a(:))) && all(isfinite(b(:))));
d = max(abs(a(:)-b(:)));
end

function comprobarRuta(carpeta,ext)
for nombre = {'corrDn','upConv'}
    esperado = fullfile(carpeta,[nombre{1} '.' ext]);
    assert(strcmpi(which(nombre{1}),esperado),'Se esperaba %s',esperado);
end
end

function restaurarEntorno(previo,ruta)
cd(previo)
path(ruta)
end
