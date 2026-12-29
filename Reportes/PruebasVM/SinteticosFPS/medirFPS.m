function medirFPS(ruta,f,periodo,marca,previo)
% Leer la parte irreducible de los AVI periódicos ya comprobados por avi.py.
v=VideoReader(char(ruta));
assert(v.Height==f.alto && v.Width==f.ancho && abs(v.FrameRate-f.fs)<0.001);
assert(abs(v.Duration*f.fs-f.n)<0.51,'Duración incompatible en %s',ruta);
assert(mod(f.n,periodo)==0);
[observar,senal,unidad]=observadorFPS(f.nombre);
val=zeros(periodo,3);
for j=1:periodo
    assert(hasFrame(v),'Faltan cuadros en %s',ruta);
    z=readFrame(v);
    assert(isequal(size(z),[f.alto f.ancho 3]));
    val(j,:)=observar(z);
end
if periodo==f.n
    assert(~hasFrame(v),'Cuadros extra en %s',ruta);
else
    assert(hasFrame(v) && v.NumFrames==f.n,'Índice incorrecto en %s',ruta);
    assert(isequal(read(v,f.n),z),'El cuadro final no coincide en %s',ruta);
end
clear v
control=isfield(f,'control') && f.control;
r=ajuste(val,f,periodo,control);
if startsWith(string(ruta),string(fullfile(pwd,'Data','Originales')))
    assert(r.sin_seguimiento==0 && abs(r.pico_Hz-f.f0)<1e-6 && r.amplitud>0);
    if f.fs==1000 && ~control, assert(abs(f.referencia-r.amplitud)<1e-6,'Control distinto en %s',f.nombre); end
end
if nargin==5
    assert(control && isequal(size(previo),[periodo 3]));
    r.antes_avi=ajuste(previo,f,periodo,true);
end
info=dir(ruta);
r.archivo=string(ruta); r.bytes=info.bytes; r.fs=f.fs; r.cuadros=f.n;
r.lecturas=periodo; r.ancho=f.ancho; r.alto=f.alto; r.f0_Hz=f.f0;
r.modo=f.modo; r.senal=senal; r.unidad=unidad;
assert(~isfile(marca));
tmp=tempname(fileparts(marca));
fid=fopen(tmp,'w','n','UTF-8'); assert(fid>0);
fprintf(fid,'%s\n',jsonencode(r)); fclose(fid);
movefile(tmp,marca);
fprintf('LEIDO %s | %d cuadros | %.6g %s | pico %.3f Hz\n',ruta,f.n,r.amplitud,unidad,r.pico_Hz);
end

function r=ajuste(val,f,periodo,control)
val=repmat(val,f.n/periodo,1);
t=(0:f.n-1)'/f.fs;
b=[ones(f.n,1) sin(2*pi*f.f0*t) cos(2*pi*f.f0*t)];
amp=NaN; pico=NaN; fase=NaN; rms=NaN; rel=NaN;
faltantes=nnz(~isfinite(val(:,1)));
if faltantes==0
    y=val(:,1);
    beta=b\y;
    amp=hypot(beta(2),beta(3));
    if amp>1e-10, fase=atan2d(beta(3),beta(2)); end
    rms=sqrt(mean((y-b*beta).^2));
    if rms>0 && amp>0, rel=20*log10(amp/sqrt(2)/rms); end
    a=abs(fft(y-mean(y)));
    [m,i]=max(a(2:floor(f.n/2)+1));
    if m>1e-9, pico=i*f.fs/f.n; end
end
fondo=b\val(:,2);
r=struct('amplitud',amp,'fase_deg',fase,'pico_Hz',pico, ...
    'rms_residuo',rms,'arm_res_dB',rel,'extremos_pct',mean(val(:,3)), ...
    'fondo_amp',hypot(fondo(2),fondo(3)),'sin_seguimiento',faltantes);
if control
    r.comunes=val(1:f.fs/10:end,1);
    assert(numel(r.comunes)==100 && faltantes==0);
end
end
