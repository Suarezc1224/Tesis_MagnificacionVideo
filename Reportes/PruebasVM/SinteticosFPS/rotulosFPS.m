function [panel,digitos]=rotulosFPS(id,a,datos,lento,esControl)
if nargin<5, esControl=false; end
% Las zonas de video empiezan en x=224,644,1064,1484 e y=144,614 (base cero).
W=1920; H=1080;
lienzo=java.awt.image.BufferedImage(W,H,1);
g=lienzo.createGraphics();
g.setRenderingHint(java.awt.RenderingHints.KEY_TEXT_ANTIALIASING,java.awt.RenderingHints.VALUE_TEXT_ANTIALIAS_ON);
g.setRenderingHint(java.awt.RenderingHints.KEY_ANTIALIASING,java.awt.RenderingHints.VALUE_ANTIALIAS_ON);
bg='0D1823'; azul='152838'; claro='F3F7FB'; suave='B8C8D5';
tintas={'FFC26C','57DFCC'};
caja(0,0,W,H,bg,0);
caja(0,0,W,90,azul,0);
caja(34,19,94,51,'264359',12);
texto(id,81,54,26,1,claro,'c');
switch id
    case "O01", titulo='Círculo   /   Movimiento horizontal'; objetivo='2 Hz';
    case "O02", titulo='Cuadrado   /   Movimiento vertical'; objetivo='2 Hz';
    case "O05", titulo='Círculo   /   Canal rojo'; objetivo='1,2 Hz';
    case "O06", titulo='Cuadrado   /   Canal azul'; objetivo='1,2 Hz';
end
texto(titulo,153,57,35,1,claro,'l');
texto(objetivo,935,56,30,0,suave,'c');
caja(1066,19,158,52,'223D50',12);
texto(sprintf('α = %d',a),1145,55,30,1,claro,'c');
if esControl
    caja(1246,19,209,52,'164448',12);
    texto('Originales MJ2',1350,53,23,1,tintas{2},'c');
end
if lento
    modo='Cámara lenta'; detalle='1 ms por cuadro  ·  Un ciclo desde 5 s';
else
    modo='Velocidad normal'; detalle='10 s  ·  Reproducción a 30 fps';
end
texto(modo,1882,36,25,1,claro,'r');
texto(detalle,1882,68,22,0,suave,'r');
texto('MUESTREO',113,126,19,1,suave,'c');
cols={'Original','EVM','PVM','Riesz'};
for col=1:4
    x=224+(col-1)*420;
    texto(cols{col},x+200,129,29,1,claro,'c');
end
for fila=1:2
    y=144+(fila-1)*470;
    tinte=tintas{fila};
    caja(35,y,6,400,tinte,4);
    caja(52,y,150,400,azul,12);
    if fila==1, fps='30'; paso='33,33 ms'; else, fps='1000'; paso='1 ms'; end
    texto(fps,127,y+81,49,1,tinte,'c');
    texto('fps',127,y+114,26,1,claro,'c');
    texto(paso,127,y+165,23,0,suave,'c');
    caja(74,y+194,106,2,'365162',0);
    texto('ÍNDICE',127,y+234,18,1,suave,'c');
    if lento
        texto('Escala por',127,y+343,20,0,suave,'c');
        texto('columna',127,y+370,20,0,suave,'c');
    else
        texto('Escala',127,y+343,20,0,suave,'c');
        texto('nativa',127,y+370,20,0,suave,'c');
    end
    for col=1:4
        x=224+(col-1)*420;
        caja(x,y+400,400,47,azul,0);
        if id=="O01" || id=="O02", unidad='px'; dec=3; else, unidad='RGB8'; dec=2; end
        amp=strrep(sprintf('%.*f',dec,datos(fila,col,1)),'.',',');
        if col==1
            texto(['Amplitud   ' amp ' ' unidad],x+200,y+432,22,1,tinte,'c');
        else
            gain=strrep(sprintf('%.2f×',datos(fila,col,2)),'.',',');
            texto([amp ' ' unidad],x+18,y+432,23,0,claro,'l');
            texto(gain,x+382,y+433,25,1,tinte,'r');
        end
    end
end
panel=rgb(lienzo,W,H);
% Diez glifos sobre fondo uniforme para actualizar el índice sin rasterizar texto por cuadro.
digitos=zeros(39,24,3,10,'uint8');
caja(0,0,240,39,azul,0);
for d=0:9, texto(num2str(d),12+24*d,30,30,1,claro,'c'); end
franja=rgb(lienzo,240,39);
for d=0:9, digitos(:,:,:,d+1)=franja(:,24*d+(1:24),:); end
g.dispose();

    function caja(x,y,w,h,hex,r)
        g.setColor(java.awt.Color.decode(['#' hex]));
        g.fillRoundRect(x,y,w,h,r,r);
    end
    function texto(str,x,y,t,b,hex,al)
        g.setFont(java.awt.Font('Segoe UI',b,t));
        g.setColor(java.awt.Color.decode(['#' hex]));
        str=char(str);
        ancho=g.getFontMetrics().stringWidth(str);
        if al=='c', x=x-round(ancho/2); elseif al=='r', x=x-ancho; end
        g.drawString(str,x,y);
    end
end

function im=rgb(lienzo,w,h)
argb=lienzo.getRGB(0,0,w,h,[],0,w);
bytes=reshape(typecast(argb(:),'uint8'),4,w,h);
im=permute(bytes([3 2 1],:,:),[3 2 1]);
end
