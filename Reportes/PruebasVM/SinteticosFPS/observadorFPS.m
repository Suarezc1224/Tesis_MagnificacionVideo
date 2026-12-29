function [observar,senal,unidad]=observadorFPS(nombre)
% El mismo estimador para los RGB8 previos al escritor y tras la decodificación.
[obs,ch,senal,unidad]=region(nombre);
observar=@(z) obtener(z(:,:,ch),obs);
end

function fila=obtener(p,obs)
fila=[obs(p) mean(p(5:14,5:14),'all') 100*(nnz(p<=1)+nnz(p>=254))/numel(p)];
end

function [obs,ch,senal,u]=region(nombre)
ch=1; u="RGB8";
switch nombre
    case {"O01_Vibracion_Circulo","video_barra_horizontal","video_2d_lissajous"}
        obs=@(x) centro(mean(double(x(196:205,:)),1)); senal="Centro X"; u="px";
    case {"O02_Vibracion_Cuadrado","video_rectangulo_vertical"}
        obs=@(x) centro(mean(double(x(:,196:205)),2)'); senal="Centro Y"; u="px";
    case {"O05_Color_Circulo","discos_rojo_verde"}
        cx=200; if startsWith(nombre,"discos"), cx=120; end
        obs=@(x) mean(x(190:210,cx-10:cx+10),'all'); senal="Rojo";
    case {"O06_Color_Cuadrado","elipse_azul_verde"}
        ch=3; obs=@(x) mean(x(190:210,190:210),'all'); senal="Azul";
    case "video_circulo_brillo"
        obs=@(x) mean(x(190:210,190:210),'all'); senal="Brillo";
    case "video_2d_malla"
        obs=@(x) mean(x(211:228,200)); senal="Borde de malla";
    case "Tesis3_QA_original"
        obs=@(x) mean(x(40:56,64)); senal="Borde QA";
    case "video_sintetico_disco_ruido"
        r=hypot((1:400)-200,(1:400)'-200);
        idx=find(r>=47 & r<=53);
        obs=@(x) mean(x(idx)); senal="Anillo";
    otherwise
        error('Falta una región de medida.');
end
end

function c=centro(p)
nivel=(mean(p(30:60))+mean(p(190:210)))/2;
i=find(p>=nivel,1,'first'); j=find(p>=nivel,1,'last');
if isempty(i) || i==1 || j==numel(p), c=NaN; return; end
c=(i-1+(nivel-p(i-1))/(p(i)-p(i-1))+j+(nivel-p(j))/(p(j+1)-p(j)))/2;
end
