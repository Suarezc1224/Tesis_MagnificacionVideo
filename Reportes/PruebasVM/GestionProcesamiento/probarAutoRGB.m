function probarAutoRGB()
% Control de activación real del modo automático y frecuencia de captura.
prev=path; restaurar=onCleanup(@() path(prev));
configurar_pruebas_vm;
d=tempname; mkdir(d); limpiar=onCleanup(@() rmdir(d,'s'));
origen=fullfile(d,'auto.avi');
crear(origen);
for metodo=["EVM","PVM"]
    configurar_vm(char(metodo));
    for j=1:2
        salida=tempname(d); mkdir(salida);
        if metodo=="EVM"
            cuotas=[0 Inf]; n=60;
            [archivo,bytes]=amplify_spatial_lpyr_temporal_ideal(origen,salida,5,16,3,5,48,.1, ...
                [],0,.01,@(~) [],struct('MemoriaMB',cuotas(j)));
        else
            cuotas=[4 Inf]; n=19;
            [nombre,bytes]=phaseAmplify(origen,5,3,5,48,salida,'MemoriaMB',cuotas(j), ...
                'useFrames',[3 21],'scaleVideo',.25,'attenuateOtherFreq',true);
            archivo=fullfile(salida,nombre);
        end
        assert(isfinite(bytes)==(j==1));
        fprintf('%s %s\n',metodo,vmModoRGB(bytes));
        if j==1, a=VideoReader(archivo); else, b=VideoReader(archivo); end
    end
    assert(a.FrameRate==24 && b.FrameRate==24);
    for k=1:n, assert(isequal(readFrame(a),readFrame(b))); end
    assert(~hasFrame(a) && ~hasFrame(b));
    clear a b
end
disp('AUTO_RGB_OK')
end

function crear(archivo)
w=VideoWriter(archivo,'Uncompressed AVI'); w.FrameRate=24; open(w);
cerrar=onCleanup(@() close(w));
[x,y]=meshgrid(1:320,1:240);
for k=1:60
    s=sin(k*pi/6)+cos(k*pi/5);
    a=120+57*cos(2*pi*(x+.22*s)/13)+21*sin((y+.5*s)/8)+7*cos(.01*x.*y);
    writeVideo(w,uint8(cat(3,a+7*s,a-4*s,a+2*s)));
end
end
