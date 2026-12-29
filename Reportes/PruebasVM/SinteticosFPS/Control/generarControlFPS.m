function generarControlFPS()
% Ocho originales del experimento de muestreo. Ejecutar desde la raíz.
raiz=fullfile(pwd,'Data');
d=fullfile(raiz,'resultados','SinteticosFPSControl');
o=fullfile(raiz,'Originales','Sinteticos','FPSControl');
if ~isfolder(o), mkdir(o); end
if ~isfolder(d), mkdir(d); end
addpath(fullfile(pwd,'Herramientas','VideosSinteticos'));
nombres=["O01_Vibracion_Circulo","O02_Vibracion_Cuadrado","O05_Color_Circulo","O06_Color_Cuadrado"];
plan=table();
for nombre=nombres
    [imagen,f0,~]=modeloSintetico(nombre);
    if f0==2, modo="Movimiento"; baja=1; alta=3;
    else, modo="IQ"; baja=.9; alta=2.3;
    end
    for fs=[30 1000]
        n=10*fs; periodo=n;
        if fs==1000, periodo=500; if f0<2, periodo=2500; end, end
        archivo=nombre+"_"+string(fs)+"fps.mj2";
        ruta="Originales/Sinteticos/FPSControl/"+archivo;
        p=fullfile(o,archivo);
        f=struct('nombre',nombre,'ruta',ruta,'fs',fs,'n',n,'periodo',periodo,'alto',400,'ancho',400,...
                 'f0',f0,'modo',modo,'baja',baja,'alta',alta,'referencia',NaN);
        plan=[plan;struct2table(f)]; %#ok<AGROW>
        sub=fullfile(d,nombre,string(fs));
        if ~isfolder(sub), mkdir(sub); end
        marca=fullfile(sub,'origen.json');
        if isfile(marca)
            r=jsondecode(fileread(marca)); meta=dir(p);
            assert(isfile(p) && r.bytes==meta.bytes && r.cuadros==n && r.error_max==0);
            continue
        end
        % Reducir la fracción de fase antes de multiplicar por 2*pi.
        den=10*fs; num=round(10*f0);
        fase=2*pi*(mod((0:n-1)*num,den)/den);
        assert(isequal(fase,repmat(fase(1:periodo),1,n/periodo)));
        temporal=fullfile(o,nombre+"_"+string(fs)+"fps_trabajo.mj2");
        if ~isfile(p) && ~isfile(temporal)
            fprintf('Generando %s %s\n',archivo,string(datetime('now')));
            escribir(temporal,fs,imagen,fase);
        end
        fuente=p;
        if ~isfile(p), fuente=temporal; end
        otro="";
        if fs==1000, otro=fullfile(o,nombre+"_30fps.mj2"); end
        fprintf('Verificando %s %s\n',archivo,string(datetime('now')));
        r=verificar(fuente,fs,imagen,fase,otro);
        if ~isfile(p), movefile(temporal,p); end
        meta=dir(p); r.bytes=meta.bytes; r.archivo=ruta; r.periodo=periodo;
        fid=fopen(marca,'w','n','UTF-8'); assert(fid>0);
        fprintf(fid,'%s\n',jsonencode(r)); fclose(fid);
        fprintf('VALIDADO %s · %d cuadros · %d comunes · error máximo 0\n',archivo,n,r.comunes);
    end
end
assert(height(plan)==8 && sum(plan.n)==41200);
lista=fullfile(d,'plan.csv');
if ~isfile(lista), writetable(plan,lista); end
end

function escribir(path,fs,imagen,fase)
w=VideoWriter(char(path),'Archival');
w.FrameRate=fs;
assert(w.LosslessCompression);
open(w); cerrar=onCleanup(@() close(w));
for i=1:numel(fase)
    im=uint8(imagen(fase(i)));
    if ismatrix(im), im=repmat(im,1,1,3); end
    writeVideo(w,im);
    if mod(i,1000)==0, fprintf('Codificados %d %s\n',i,string(datetime('now'))); end
end
clear cerrar
end

function r=verificar(path,fs,imagen,fase,otro)
v=VideoReader(char(path));
n=numel(fase);
assert(v.Width==400 && v.Height==400 && abs(v.FrameRate-fs)<1e-5 && abs(v.Duration*fs-n)<.51);
comunes=0;
if strlength(otro)>0, a=VideoReader(char(otro)); end
for i=1:n
    assert(hasFrame(v)); im=readFrame(v);
    obj=uint8(imagen(fase(i)));
    if ismatrix(obj), obj=repmat(obj,1,1,3); end
    assert(isequal(im,obj) && isa(im,'uint8'),'Diferencia de síntesis en %s cuadro %d',path,i);
    if fs==1000 && mod(i-1,100)==0
        if i>1, readFrame(a); readFrame(a); end
        im30=readFrame(a);
        assert(isequal(im,im30),'Diferencia a t = %g s',(i-1)/fs);
        comunes=comunes+1;
    end
    if mod(i,1000)==0, fprintf('Verificados %d %s\n',i,string(datetime('now'))); end
end
assert(~hasFrame(v) && (fs==30 || comunes==100));
r=struct('ancho',v.Width,'alto',v.Height,'fps',v.FrameRate,'cuadros',n,...
    'duracion',v.Duration,'perfil','Archival','comunes',comunes,'error_max',0);
end
