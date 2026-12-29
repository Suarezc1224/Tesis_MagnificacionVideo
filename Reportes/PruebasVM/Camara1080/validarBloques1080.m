function validarBloques1080()
    inicial=path; restaurar=onCleanup(@() path(inicial));
    addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'));
    dirHD=fullfile(pwd,'Data','resultados','Camara1080');
    ruta=fullfile(dirHD,'equivalencia.csv');
    if isfile(ruta)
        a=readtable(ruta);
        assert(height(a)==6 && all(a.rmsRGB8<=.25));
        return
    end
    res=table();
    for n=[30 31]
        tmp=tempname; mkdir(tmp);
        fin=onCleanup(@() rmdir(tmp,'s'));
        fuente=fullfile(tmp,'t.avi');
        muestra(fuente,n);
        f=struct('alpha',4,'n',n,'fs',25,'banda',[.7 3.9]);
        configurar_vm('EVM');
        base=amplify_spatial_lpyr_temporal_ideal(fuente,tmp,f.alpha,16,f.banda(1), ...
            f.banda(2),f.fs,0,[],0,.01,@(~) [],struct('MemoriaMB',4));
        prueba=fullfile(tmp,'e.avi');
        evm1080(fuente,prueba,f,@(~,~) []);
        res=[res;comparar(base,prueba,n,"EVM",0)];
        configurar_vm('PVM');
        nom=phaseAmplify(fuente,f.alpha,f.banda(1),f.banda(2),f.fs,tmp,'sigma',3, ...
            'pyrType','octave','scaleVideo',1,'temporalFilter',@FIRWindowBP,'MemoriaMB',4);
        for limite=[3 Inf]
            prueba=fullfile(tmp,sprintf('p%d.avi',isinf(limite)));
            op=pvm1080(fuente,prueba,f,@(~,~) [],limite);
            res=[res;comparar(fullfile(tmp,nom),prueba,n,"PVM",numel(op.bandasPorGrupo))];
        end
        clear fin
    end
    disp(res)
    assert(all(res.rmsRGB8<=.25));
    writetable(res,ruta);
end

function muestra(p,n)
    v=VideoReader(fullfile('Data','Originales','CamaraPropia','C0075.MP4'));
    w=VideoWriter(p,'Uncompressed AVI'); w.FrameRate=25;
    open(w); cerrar=onCleanup(@() close(w));
    for k=1:n
        x=readFrame(v);
        writeVideo(w,x(85:212,1041:1232,:));
    end
end

function fila=comparar(a,b,n,metodo,grupos)
    x=VideoReader(a); y=VideoReader(b);
    assert(x.Width==192 && x.Height==128 && y.Width==192 && y.Height==128);
    suma=0; maxRGB8=0;
    for i=1:n
        z=double(readFrame(x))-double(readFrame(y));
        suma=suma+mean(z.^2,'all');
        maxRGB8=max(maxRGB8,max(abs(z),[],'all'));
    end
    assert(~hasFrame(x) && ~hasFrame(y));
    rmsRGB8=sqrt(suma/n);
    fila=table(metodo,n,grupos,rmsRGB8,maxRGB8);
end
