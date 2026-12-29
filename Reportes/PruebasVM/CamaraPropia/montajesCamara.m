function montajesCamara()
% Vista para el navegador. Nunca se mide sobre esta compresión adicional.
    d=fullfile(pwd,'Data','resultados','CamaraPropia');
    planes=dir(fullfile(d,'*','plan.json'));
    for k=1:numel(planes)
        carpeta=planes(k).folder;
        a=jsondecode(fileread(fullfile(carpeta,'plan.json')));
        for prefijo={'','W_','B_'}
            pref=prefijo{1};
            ruta=fullfile(carpeta,[pref 'Comparacion.mp4']);
            if isfile(ruta) || ~isfile(fullfile(carpeta,[pref 'Riesz.json'])), continue; end
            generar(carpeta,ruta,pref,a);
        end
    end
end

function generar(d,ruta,pref,a)
    met={'EVM','PVM','Riesz'};
    for k=1:3
        v{k}=VideoReader(fullfile(d,[pref met{k} '.avi']));
    end
    tmp=[tempname '.mp4'];
    w=VideoWriter(tmp,'MPEG-4'); w.FrameRate=a.fps; w.Quality=100;
    open(w); cerrar=onCleanup(@() close(w));
    for j=1:a.n
        writeVideo(w,cat(2,readFrame(v{1}),readFrame(v{2}),readFrame(v{3})));
    end
    clear cerrar
    for k=1:3, assert(~hasFrame(v{k})); end
    z=VideoReader(tmp);
    assert(z.Width==384 && z.Height==128 && abs(z.FrameRate-a.fps)<.05);
    clear z
    movefile(tmp,ruta);
    fprintf('%s %scomparacion de %d cuadros\n',a.id,pref,a.n)
end
