function fuente=fuenteRawY16(archivo,alto,ancho,tipo)
% FUENTERAWY16 Pila RAW sin cabecera, por filas, little-endian.
arguments
    archivo (1,1) string
    alto (1,1) double {mustBeInteger,mustBePositive}
    ancho (1,1) double {mustBeInteger,mustBePositive}
    tipo (1,1) string {mustBeMember(tipo,["int16","uint16"])}
end
assert(isfile(archivo),'No existe el RAW de entrada.');
d=dir(archivo);
n=d.bytes/(2*alto*ancho);
assert(n>=3 && n==fix(n),'Tamaño RAW incompatible con las dimensiones.');
fuente=struct('alto',alto,'ancho',ancho,'n',n,'tipo',char(tipo),...
    'abrir',@()abrir(archivo,alto,ancho,tipo));
end

function [leer,terminar,cierre]=abrir(archivo,h,w,tipo)
f=fopen(archivo,'r','ieee-le');
assert(f>=0,'No se pudo abrir la entrada.');
cierre=onCleanup(@()fclose(f));
leer=@(cuantos)leerRaw(f,h,w,tipo,cuantos);
terminar=@()comprobarFin(f);
end

function b=leerRaw(f,h,w,tipo,cuantos)
v=fread(f,h*w*cuantos,['*' char(tipo)]);
assert(numel(v)==h*w*cuantos,'Entrada RAW truncada.');
b=permute(reshape(v,w,h,cuantos),[2 1 3]);
end

function comprobarFin(f)
assert(isempty(fread(f,1,'*uint8')),'La entrada tiene datos sobrantes.');
end
