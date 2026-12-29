function result = pyrConv(operation, im, filt, edges, step, start, stop, result)
% Correlación/reducción y expansión/convolución de matlabPyrTools.
% Convenciones de E. Simoncelli (convolve.c, edges.c, upConv.c).
% Solo operaciones numéricas locales. El acumulador se devuelve por valor.

validEdges = {'circular', 'reflect1', 'reflect2', 'qreflect2', ...
              'repeat', 'zero', 'extend', 'dont-compute'};
if ~any(strcmp(edges, validEdges))
  error('Unknown edge mode "%s".', edges);
end

rows = start(1):step(1):stop(1);
cols = start(2):step(2):stop(2);
before = floor(size(filt)/2);
after = size(filt) - 1 - before;

if strcmp(operation, 'reduce')
  padded = localPad(im, before, after, edges, false);
  filtered = conv2(padded, rot90(filt, 2), 'valid');
  result = filtered(rows, cols);
  if strcmp(edges, 'dont-compute')
    result(rows <= before(1) | rows > size(im,1)-after(1), :) = 0;
    result(:, cols <= before(2) | cols > size(im,2)-after(2)) = 0;
  end
elseif strcmp(operation, 'expand')
  outputSize = size(result);
  % upConv.c completa los filtros pares con un cero en estos tres modos.
  if any(2*before+1 > outputSize) && any(strcmp(edges, {'reflect1','repeat','extend'}))
    error('Padded FILT dimensions cannot exceed RES dimensions.');
  end
  expanded = zeros(outputSize);
  expanded(rows, cols) = im;
  if strcmp(edges, 'dont-compute')
    % Excluir las muestras cuyo filtro saldría de la imagen de destino.
    invalidRows = rows <= before(1) | rows > outputSize(1)-after(1);
    invalidCols = cols <= before(2) | cols > outputSize(2)-after(2);
    expanded(rows(invalidRows), :) = 0;
    expanded(:, cols(invalidCols)) = 0;
  end

  if strcmp(edges, 'qreflect2')
    % En este modo el MEX pliega la salida como la traspuesta de corrDn.
    fullImage = conv2(expanded, filt, 'full');
    r = localIndices(1-before(1):outputSize(1)+after(1), outputSize(1), edges);
    c = localIndices(1-before(2):outputSize(2)+after(2), outputSize(2), edges);
    indices = bsxfun(@plus, r(:), (c-1)*outputSize(1));
    folded = accumarray(indices(:), fullImage(:), [numel(result) 1]);
    result = result + reshape(folded, outputSize);
  else
    % En convolución se intercambian los márgenes. Para un filtro par
    % esto conserva el origen sin tener que añadir un cero al núcleo.
    padded = localPad(expanded, after, before, edges, true);
    result = result + conv2(padded, filt, 'valid');
  end
else
  error('Unknown convolution operation "%s".', operation);
end
end

function padded = localPad(im, before, after, edges, expanding)
[m,n] = size(im);
rows = 1-before(1):m+after(1);
cols = 1-before(2):n+after(2);
if strcmp(edges, 'zero') || strcmp(edges, 'dont-compute')
  padded = zeros(m+before(1)+after(1), n+before(2)+after(2));
  padded(before(1)+(1:m), before(2)+(1:n)) = im;
  return
end

r = localIndices(rows, m, edges);
c = localIndices(cols, n, edges);
padded = im(r,c);
if expanding
  % En internal_expand de convolve.c, una huella que toca ambos
  % extremos se procesa solo desde el primero. Omitir la contribución
  % reflejada del centro en el margen final, antes de aplicar extend.
  if strcmp(edges,'reflect1') || strcmp(edges,'extend')
    omit = [m n] == 2*after+1;
  elseif strcmp(edges,'reflect2')
    omit = [m n] == 2*after;
  else
    omit = [false false];
  end
  if omit(1) && after(1)>0, padded(end,:) = 0; end
  if omit(2) && after(2)>0, padded(:,end) = 0; end
end
if strcmp(edges, 'extend')
  % Reflexión impar respecto al valor del borde. En las esquinas
  % se refleja una sola vez respecto al píxel común a ambos lados.
  outR = rows < 1 | rows > m;
  outC = cols < 1 | cols > n;
  edgeR = min(max(rows,1),m);
  edgeC = min(max(cols,1),n);
  padded(outR,:) = 2*im(edgeR(outR),edgeC) - padded(outR,:);
  padded(~outR,outC) = 2*im(:,edgeC(outC)) - padded(~outR,outC);
end
end

function indices = localIndices(coords, len, edges)
switch edges
  case 'circular'
    indices = mod(coords-1, len) + 1;
  case 'repeat'
    indices = min(max(coords,1),len);
  case {'reflect1','extend'}
    % El extremo pertenece a la imagen una sola vez.
    if len == 1
      indices = ones(size(coords));
    else
      indices = len - abs(mod(coords-1, 2*len-2) - (len-1));
    end
  case {'reflect2','qreflect2'}
    % El extremo se repite al otro lado de la frontera.
    pos = mod(coords-1, 2*len);
    indices = 1 + min(pos, 2*len-1-pos);
end
end
