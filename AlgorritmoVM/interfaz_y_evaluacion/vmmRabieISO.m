function [salida,p] = vmmRabieISO(cuadro)
% HM-ACWMF de Rabie (2004), doi:10.1117/1.1668279, §5, ecs. 5–10.
% Perfil de las figs. 8–9. Las varianzas describen esa escena, no la cámara del usuario.
    validateattributes(cuadro,{'uint8'},{'nonempty','size',[NaN NaN 3]});
    p = struct('method','HM-ACWMF','doi','10.1117/1.1668279', ...
        'profile','Rabie2004-Fig8-9','colorSpace','CIELAB-D65','varianceLab',[21.4 30.4 71.3], ...
        'maxWindow',[5 13 13],'minWindow',3,'zeta',[1 4 4],'eta',0.8, ...
        'boundary','replicate','temporal',false);
    lab = rgb2lab(im2double(cuadro));
    for c = 1:3
        lab(:,:,c) = filtrarCanal(lab(:,:,c),p.varianceLab(c),p.zeta(c), ...
            p.eta,(p.maxWindow(c)-1)/2,(p.minWindow-1)/2);
    end
    salida = im2uint8(lab2rgb(lab));
end

function y = filtrarCanal(x,ruido,zeta,eta,r,rmin)
    [h,w] = size(x);
    y = zeros(h,w);
    % Cada bloque toma su margen del cuadro entero, sin costuras internas.
    for i = 1:128:h
        filas = i:min(i+127,h);
        for j = 1:256:w
            cols = j:min(j+255,w);
            b = x(max(1,min(h,i-r:filas(end)+r)),max(1,min(w,j-r:cols(end)+r)));
            y(filas,cols) = bloque(b,ruido,zeta,eta,r,rmin);
        end
    end
end

function y = bloque(b,ruido,zeta,eta,r,rmin)
    [h,w] = size(b);
    [fila,col] = ndgrid(r+1:h-r,r+1:w-r);
    centro = fila(:) + h*(col(:)-1);
    pos = fila(:)+1 + (h+1)*col(:);
    s = integralLocal(b);
    q = integralLocal(b.^2);
    % §5.2. Distancias al límite derecho, izquierdo, superior e inferior.
    d = repmat(r,numel(pos),4);
    [~,v] = momentos(s,q,pos,d);
    adaptar = find(v-ruido > zeta*ruido);
    d(adaptar,:) = rmin;
    for eje = 1:4
        activos = adaptar;
        for paso = rmin+1:r
            if isempty(activos), break; end
            prueba = d(activos,:);
            prueba(:,eje) = paso;
            [~,nueva] = momentos(s,q,pos(activos),prueba);
            % Comparar varianzas observadas equivale a restar el mismo ruido.
            activos = activos(nueva < v(activos));
            d(activos,eje) = paso;
        end
    end
    [media,v,n] = momentos(s,q,pos,d);
    alfa = sqrt(max(0,v-ruido)./max(v,ruido));
    x = b(centro);
    H = media;
    borde = alfa > eta;
    H(borde) = x(borde);
    peso = 1 + alfa.*(n-1);
    % Con más de la mitad del peso, la mediana ya es el centro.
    idx = find(borde & peso <= n-1);
    if ~isempty(idx)
        H(idx) = medianaCentral(b,centro(idx),d(idx,:),n(idx),peso(idx),r);
    end
    y = reshape(alfa.*x + (1-alfa).*H,size(fila));
end

function s = integralLocal(b)
    s = zeros(size(b)+1);
    s(2:end,2:end) = cumsum(cumsum(b,1),2);
end

function [m,v,n] = momentos(s,q,pos,d)
    salto = size(s,1);
    izq = pos - (d(:,2)+1)*salto;
    der = pos + d(:,1)*salto;
    a = izq-d(:,3)-1; b = der-d(:,3)-1;
    c = izq+d(:,4);   e = der+d(:,4);
    n = (1+d(:,1)+d(:,2)).*(1+d(:,3)+d(:,4));
    m = (s(e)-s(c)-s(b)+s(a))./n;
    v = max(0,(q(e)-q(c)-q(b)+q(a))./n-m.^2);
end

function y = medianaCentral(b,centro,d,n,peso,r)
    [df,dc] = ndgrid(-r:r,-r:r);
    df = df(:)'; dc = dc(:)';
    offsets = df + size(b,1)*dc;
    y = b(centro);
    for i = 1:1024:numel(centro)
        k = (i:min(i+1023,numel(centro)))';
        muestras = b(centro(k)+offsets);
        fuera = dc>d(k,1) | dc < -d(k,2) | df < -d(k,3) | df>d(k,4);
        muestras(fuera) = Inf;
        muestras = sort(muestras,2);
        % El peso adicional del centro restringe la mediana a estos dos rangos.
        mitad = (n(k)-1+peso(k))/2;
        base = (1:numel(k))';
        lo = base + (ceil(mitad-peso(k)+1)-1)*numel(k);
        hi = base + (ceil(mitad)-1)*numel(k);
        y(k) = min(muestras(hi),max(muestras(lo),y(k)));
    end
end
