function [tablas,n]=comprobar_mjpeg(avi)
% Comparar las tablas JPEG codificadas en TODOS los cuadros, no solo la opción Quality.
fid=fopen(avi,'rb'); assert(fid>=0);
b=fread(fid,Inf,'*uint8')'; fclose(fid);
p=strfind(char(b),char([255 216])); q=strfind(char(b),char([255 219]));
assert(~isempty(p) && ~isempty(q) && contains(char(b(1:500)),'MJPG'),'Falta encabezado MJPEG.');
n=numel(p); filas=cell(n,1); p(end+1)=numel(b)+1;
for j=1:n
    idx=q(q>p(j) & q<p(j+1));
    assert(~isempty(idx),'Falta tabla de cuantización en el cuadro %d.',j);
    t=[];
    for ii=idx
        lon=double(b(ii+2))*256+double(b(ii+3));
        t=[t b(ii+4:ii+1+lon)]; %#ok<AGROW>
    end
    filas{j}=t;
    assert(isequal(t,filas{1}),'Compresión variable.');
end
tablas=filas{1};
end
