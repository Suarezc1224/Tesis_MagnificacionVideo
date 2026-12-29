function testRabieISO()
% Referencia escalar de las ecs. 5–10 con medianas ponderadas por suma de pesos.
    [i,j] = ndgrid(1:15,1:19);
    x = uint8(cat(3,80+mod(i.*j+3*i,51),95+mod(7*i+5*j,37), ...
        100+mod(3*i.^2+j,45)+40*(j>10)));
    [esperada,uso] = referencia(x);
    actual = vmmRabieISO(x);
    assert(isequal(actual,esperada),'Resultados distintos de la referencia por ventana.');
    % El centro rojo tiene un valor extremo de a* en una ventana de 13 × 13.
    % Su peso es alto pero insuficiente para imponer la mediana.
    punto = repmat(uint8(reshape([0 160 0],1,1,3)),[13 13 1]);
    punto(7,7,:) = [255 0 0];
    [esperada,usoPunto] = referencia(punto);
    assert(isequal(vmmRabieISO(punto),esperada));
    assert(usoPunto(2)>0,'El centro debe cambiar por la mediana ponderada.');
    escalon = repmat(uint8([20 21 23 25 28 180 181 182 183 184]),[7 1 3]);
    [esperada,usoEscalon] = referencia(escalon);
    assert(isequal(vmmRabieISO(escalon),esperada));
    assert(usoEscalon(4)>0,'El escalón debe provocar ventanas asimétricas.');
    assert(uso(3)>0 && usoPunto(1)>0,'Se requieren media y mediana.');
    plano = repmat(uint8(reshape([18 90 200],1,1,3)),[5 6 1]);
    assert(isequal(plano,vmmRabieISO(plano)));
    % El margen de seis píxeles debe ser suficiente aun cruzando dos bloques.
    x = repmat(x,[10 15 1]);
    y = vmmRabieISO(x);
    recorte = vmmRabieISO(x(120:138,248:266,:));
    assert(isequal(y(126:132,254:260,:),recorte(7:13,7:13,:)));
    disp('Rabie correcto frente a ventanas explícitas, campo uniforme y cruce de bloques.');
end

function [rgb,uso] = referencia(rgb)
    lab = rgb2lab(im2double(rgb));
    resultado = lab;
    uso = zeros(1,4);
    ruido = [21.4 30.4 71.3];
    zeta = [1 4 4];
    radio = [2 6 6];
    for canal = 1:3
        x = lab(:,:,canal);
        for i = 1:size(x,1)
            for j = 1:size(x,2)
                d = radio(canal)*ones(1,4);
                v = ventana(x,i,j,d);
                T = var(v(:),1)-ruido(canal);
                if T > zeta(canal)*ruido(canal)
                    d(:) = 1;
                    for eje = 1:4
                        while d(eje)<radio(canal)
                            nuevo = d;
                            nuevo(eje) = nuevo(eje)+1;
                            v = ventana(x,i,j,nuevo);
                            if var(v(:),1)-ruido(canal) >= T, break; end
                            d = nuevo;
                        end
                    end
                end
                uso(4) = uso(4) + (d(1)~=d(2) || d(3)~=d(4));
                v = ventana(x,i,j,d);
                senal = max(0,var(v(:),1)-ruido(canal));
                alfa = sqrt(senal/(senal+ruido(canal)));
                if alfa > 0.8
                    pesos = ones(size(v));
                    pesos(d(3)+1,d(2)+1) = 1+alfa*(numel(v)-1);
                    [valores,orden] = sort(v(:));
                    h = valores(find(cumsum(pesos(orden))>=sum(pesos(:))/2,1));
                    uso(1) = uso(1)+1;
                    uso(2) = uso(2)+(h~=x(i,j));
                else
                    h = mean(v(:));
                    uso(3) = uso(3)+1;
                end
                resultado(i,j,canal) = alfa*x(i,j)+(1-alfa)*h;
            end
        end
    end
    rgb = im2uint8(lab2rgb(resultado));
end

function v = ventana(x,i,j,d)
    filas = max(1,min(size(x,1),i-d(3):i+d(4)));
    cols = max(1,min(size(x,2),j-d(2):j+d(1)));
    v = x(filas,cols);
end
