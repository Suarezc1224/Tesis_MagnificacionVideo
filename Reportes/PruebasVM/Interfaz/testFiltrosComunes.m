function testFiltrosComunes()
    configurar_pruebas_vm;
    % Regresión del retiro del perfil común. Cada motor usa sus filtros.
    fs=24; lo=1.5; hi=2.5;
    t=(0:47)/fs;
    d=tempname; mkdir(d); limpiar=onCleanup(@() rmdir(d,'s')); %#ok<NASGU>
    entrada=fullfile(d,'test.avi');
    w=VideoWriter(entrada,'Uncompressed AVI'); w.FrameRate=fs; open(w);
    [xx,yy]=meshgrid(1:64);
    for k=1:48
        % 1 Hz cae en la transición del FIR corto, fuera de la máscara ideal.
        % Con sólo 2 y 8 Hz el redondeo a 8 bits puede ocultar esa diferencia.
        s=sin(4*pi*t(k))+.6*sin(16*pi*t(k))+.8*sin(2*pi*t(k));
        base=120+55*cos(2*pi*(xx-.4*s)/10)+8*sin(yy/3);
        writeVideo(w,uint8(cat(3,base+8*s,base-2*s,base+5*s)));
    end
    close(w);
    fuente=VideoReader(entrada); original=read(fuente); clear fuente
    configurar_vm('Riesz');
    estado=rieszInitialize(zeros(64),fs,6,lo,hi);
    [b,a]=butter(1,[lo hi]/(fs/2),'bandpass');
    assert(isequal(estado.b,b) && isequal(estado.a,a));
    try
        rieszMagnifyVideo(entrada,fullfile(d,'rechazado.avi'),6,lo,hi,'CommonFilter','FIR');
        error('Se aceptó un filtro alternativo en Riesz.');
    catch err
        assert(contains(err.message,'CommonFilter'));
    end
    for familia={'EVM','PVM','Riesz'}
        try
            magnificarColorPiramide(familia{1},entrada,fullfile(d,'rechazado.avi'),6,lo,hi,fs,[],struct('profile','Comun'));
            error('Se aceptó el perfil retirado en color.');
        catch err
            assert(strcmp(err.identifier,'VM:PerfilTemporal'));
        end
    end
    configurar_vm('EVM');
    try
        amplify_spatial_lpyr_temporal_ideal(entrada,d,6,16,lo,hi,fs,0,[],0,.01,@(~) [],4096,'FIR');
        error('Se aceptó el perfil retirado en EVM.');
    catch err
        assert(strcmp(err.identifier,'VM:FiltroEVM'));
    end
    configurar_vm('PVM');
    try
        phaseAmplify(entrada,6,lo,hi,fs,d,'CommonFilter','Ideal');
        error('Se aceptó el perfil retirado en PVM.');
    catch err
        assert(contains(err.message,'CommonFilter'));
    end
    for modo=["Movimiento","Color"]
        f=table("T01","Prueba",string(entrada),"Sintética",modo,"64x64",48,fs,6,lo,hi, ...
            'VariableNames',{'Escena','Descripcion','Video','Tipo_video','Magnificacion','Resolucion', ...
            'Cuadros','FPS','Alfa','Desde_Hz','Hasta_Hz'});
        filas=vmmMedirTrio(f,fullfile(d,char(modo)));
        esperado=["Ideal";"FIR (Hamming)";"Butterworth pasabanda"];
        if modo=="Color", esperado(:)="Ideal"; end
        assert(isequal(filas.Filtro_Temporal,esperado) && all(filas.Complemento=="No"));
        for k=1:3
            parametros=jsondecode(filas.Parametros(k));
            assert(strcmp(parametros.PerfilTemporal,'Referencia'));
        end
    end
    disp('LOTE_REFERENCIA_OK');
    control=amplitud(original,'Movimiento');
    for familia={'EVM','PVM'}
        nombre=familia{1}; configurar_vm(nombre);
        videos=cell(1,3);
        filtros={@FIRWindowBP,@differenceOfButterworths,@differenceOfIIR};
        for j=1:3
            if strcmp(nombre,'PVM')
                archivo=phaseAmplify(entrada,6,lo,hi,fs,d,'pyrType','octave','sigma',2,'temporalFilter',filtros{j});
                assert(contains(archivo,func2str(filtros{j})));
                salida=fullfile(d,archivo);
            elseif j==1
                salida=amplify_spatial_lpyr_temporal_ideal(entrada,d,6,16,lo,hi,fs,0,[]);
            elseif j==2
                salida=amplify_spatial_lpyr_temporal_butter(entrada,d,6,16,lo,hi,fs,0,[]);
            else
                salida=amplify_spatial_lpyr_temporal_iir(entrada,d,6,16,.4,.05,0,[]);
            end
            v=VideoReader(salida); videos{j}=read(v);
            assert(v.FrameRate==fs && isequal(size(videos{j}),[64 64 3 48]));
            clear v
            ganancia=amplitud(videos{j},'Movimiento')/control;
            fprintf('%s %d ganancia a 2 Hz %.3f\n',nombre,j,ganancia);
            assert(isfinite(ganancia) && ganancia>1);
            for i=1:j-1, assert(~isequal(videos{j},videos{i})); end
        end
    end
    disp('FILTROS_REFERENCIA_OK');
end

function a=amplitud(video,modo)
    rgb=double(video(13:52,13:52,:,25:48));
    if strcmp(modo,'IQ')
        s=mean(rgb(:,:,1,:)-rgb(:,:,2,:),[1 2]);
    else
        y=.299*rgb(:,:,1,:)+.587*rgb(:,:,2,:)+.114*rgb(:,:,3,:);
        if strcmp(modo,'Movimiento')
            s=angle(mean(y.*exp(-2i*pi*(13:52)/10),[1 2]));
        else
            s=mean(y,[1 2]);
        end
    end
    a=2*abs(exp(-2i*pi*2*(0:23)/24)*s(:))/24;
end
