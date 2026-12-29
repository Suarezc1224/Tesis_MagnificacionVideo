function [salida,p] = vmmVideoISO(cuadros,centro,p)
% Jin et al., CVPR 2025, §3.2. Adaptación sin redes de la etapa de video.
% Hasta dos vecinos por lado. El perfil del primer cuadro se reutiliza.
    validateattributes(cuadros,{'cell'},{'vector','nonempty'});
    validateattributes(centro,{'numeric'},{'scalar','integer','>=',1,'<=',numel(cuadros)});
    assert(centro<=3 && numel(cuadros)-centro<=2,'VM:VentanaISO','Máximo dos vecinos por lado.');
    base = separar(cuadros{centro});
    if nargin<3
        p = struct('method','Jin2025-adapted','doi','10.1109/CVPR52734.2025.00200', ...
            'temporal',true,'radius',2,'timeBoundary','available','colorSpace','YCbCr-full-255', ...
            'alignment','Farneback','scale',0.25,'tile',8,'stride',4, ...
            'sigmaYCbCr',estimarRuido(base),'noise','MAD-HH-first-frame', ...
            'levels',3,'spatialSigma',1,'rangeFactor',1.5,'cutFloor',24,'cutFactor',4);
    end

    % No propagar información a través de un cambio brusco de escena.
    vecinos = {};
    for sentido = [-1 1]
        for k = centro+sentido:sentido:centro+2*sentido
            if k<1 || k>numel(cuadros), break; end
            candidato = separar(cuadros{k});
            assert(isequal(size(base),size(candidato)),'VM:TamanoISO','Resoluciones distintas.');
            alineado = alinear(base,candidato,p.scale);
            errorCanal = reshape(mean(abs(alineado-base),[1 2]),1,3);
            if any(errorCanal>max(p.cutFloor,p.cutFactor*p.sigmaYCbCr)), break; end
            vecinos{end+1} = alineado; %#ok<AGROW>
        end
    end
    for c = 1:3
        plano = fusion(base(:,:,c),vecinos,c,p);
        base(:,:,c) = piramideBilateral(plano,p.sigmaYCbCr(c)/sqrt(1+numel(vecinos)),p);
    end
    Y = base(:,:,1);
    R = Y + 1.402*base(:,:,3);
    B = Y + 1.772*base(:,:,2);
    G = (Y-0.299*R-0.114*B)/0.587;
    salida = uint8(cat(3,R,G,B));
end

function a = separar(rgb)
    validateattributes(rgb,{'uint8'},{'nonempty','size',[NaN NaN 3]});
    x = single(rgb);
    Y = 0.299*x(:,:,1)+0.587*x(:,:,2)+0.114*x(:,:,3);
    a = cat(3,Y,(x(:,:,3)-Y)/1.772,(x(:,:,1)-Y)/1.402);
end

function sigma = estimarRuido(x)
    % Detalle diagonal con norma unitaria. Límites locales en niveles de 8 bits.
    sigma = ones(1,3);
    if size(x,1)<2 || size(x,2)<2, return; end
    for c = 1:3
        d = conv2(x(:,:,c),single([1 -1;-1 1]/2),'valid');
        mad = median(abs(d(:)-median(d(:))));
        sigma(c) = min(25,max(1,double(mad)/0.67448975));
    end
end

function b = alinear(a,b,escala)
    [h,w,~] = size(a);
    if min(h,w)<2, b = a; return; end
    sz = max([16 16],ceil([h w]*escala));
    flujo = opticalFlowFarneback;
    estimateFlow(flujo,imresize(a(:,:,1),sz)/255);
    v = estimateFlow(flujo,imresize(b(:,:,1),sz)/255);
    x = single(1:w)+imresize(v.Vx,[h w],'bilinear')*(w/sz(2));
    y = single((1:h)')+imresize(v.Vy,[h w],'bilinear')*(h/sz(1));
    valido = x>=1 & x<=w & y>=1 & y<=h;
    for c = 1:3
        plano = interp2(b(:,:,c),x,y,'linear',0);
        ref = a(:,:,c);
        plano(~valido) = ref(~valido);
        b(:,:,c) = plano;
    end
end

function y = fusion(x,vecinos,c,p)
    % Hasinoff et al. (2016), ecs. 6–7. Cuatro rejillas sin solapamiento
    % interno permiten sumar los bloques con salto de media ventana.
    if isempty(vecinos), y = x; return; end
    [h,w] = size(x);
    n = p.tile; s = p.stride;
    filas = max(1,min(h,1-s:ceil(h/s)*s+s));
    cols = max(1,min(w,1-s:ceil(w/s)*s+s));
    ref = x(filas,cols);
    otros = cellfun(@(z) z(filas,cols,c),vecinos,'UniformOutput',false);
    t = single(0.5-0.5*cos(2*pi*((0:n-1)+0.5)/n));
    ventana = t'*t;
    potencia = single(n^2*2*8/16*p.sigmaYCbCr(c)^2);
    [alto,ancho] = size(ref);
    delta = (0:n-1)' + alto*(0:n-1);
    y = ref;
    for i = [1 1+s]
        for j = [1 1+s]
            inicio = (i:n:alto-n+1)' + alto*((j:n:ancho-n+1)-1);
            for k = 1:2048:numel(inicio)
                idx = delta + reshape(inicio(k:min(k+2047,end)),1,1,[]);
                central = ref(idx);
                suma = zeros(size(central),'single');
                for z = 1:numel(otros)
                    D = fft2((otros{z}(idx)-central).*ventana);
                    suma = suma + D.*(potencia./(abs(D).^2+potencia));
                end
                y(idx) = y(idx)+real(ifft2(suma))./(1+numel(otros));
            end
        end
    end
    y = y(s+(1:h),s+(1:w));
end

function y = piramideBilateral(x,sigma,p)
    bandas = cell(1,p.levels);
    for l = 1:p.levels-1
        baja = imresize(x,0.5,'bilinear');
        bandas{l} = x-imresize(baja,size(x),'bilinear');
        x = baja;
    end
    bandas{end} = x;
    for l = p.levels:-1:1
        b = bandas{l};
        [h,w] = size(b);
        suma = zeros(h,w,'single');
        pesos = suma;
        rango = p.rangeFactor*sigma/2^(l-1);
        for i = -1:1
            for j = -1:1
                vecino = b(max(1,min(h,(1:h)+i)),max(1,min(w,(1:w)+j)));
                peso = exp(-0.5*((i*i+j*j)/p.spatialSigma^2+((vecino-b)/rango).^2));
                suma = suma+peso.*vecino;
                pesos = pesos+peso;
            end
        end
        if l == p.levels
            y = suma./pesos;
        else
            y = imresize(y,[h w],'bilinear') + suma./pesos;
        end
    end
end
