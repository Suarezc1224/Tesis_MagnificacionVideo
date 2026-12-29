function resumen = probar_recon_wpyr()
%PROBAR_RECON_WPYR Compara la síntesis local con reconWpyr original y sus MEX.
% Ejecutar en Reportes/PruebasVM. El código de producción no carga los MEX.
    origen=pwd; ruta=path;
    restaurar=onCleanup(@() restaurarEntorno(origen,ruta));
    pruebas=fileparts(mfilename('fullpath'));
    repo=fileparts(fileparts(pruebas));
    original=fullfile(repo,'Algoritmos','EVM_Matlab','matlabPyrTools');
    casos=crearCasos();
    tolerancia=1e-9;
    addpath(original,'-begin');
    cd(fullfile(original,'MEX'));
    validarRuta(original,true);
    ref=cell(size(casos));
    for i=1:numel(casos)
        ref{i}=calcular(casos{i});
    end

    cd(pruebas);
    path(ruta);
    familias={'EVM','PVM'};
    resumen=struct();
    for k=1:numel(familias)
        familia=familias{k};
        raiz=configurar_pruebas_vm(familia);
        validarRuta(fullfile(raiz,familia,'matlabPyrTools'),false);
        peor=zeros(1,4);
        mapas=0;
        for i=1:numel(casos)
            c=casos{i};
            base=ref{i};
            local=calcular(c);
            assert(isequal(local.ind,base.ind),'PIND difiere en el caso %d.',i);
            errores=[distancia(local.p,base.p),0,0,0];
            for j=1:numel(base.im)
                errores(2)=max(errores(2),distancia(local.im{j},base.im{j}));
            end
            mapas=mapas+numel(base.im);
            % Aislar la síntesis usando exactamente los coeficientes de origen.
            r=reconWpyr(base.p,base.ind,c.filtro,c.borde);
            errores(3)=distancia(r,base.im{1});
            errores(4)=distancia(local.im{1},local.im{2}+local.im{3});
            assert(all(errores<tolerancia),'Diferencia en %s, caso %d, %s, %s.', ...
                familia,i,c.filtro,c.borde);
            assert(norm(local.im{3},'fro')>1e-8,'Detalles nulos en el caso %d.',i);
            peor=max(peor,errores);
            if c.identidad
                rec=local.im{1}(1:size(c.a,1),1:size(c.a,2));
                err=norm(rec-c.a,'fro')/norm(c.a,'fro');
                assert(err<tolerancia,'Error de reconstrucción en el caso %d.',i);
                fprintf('%s %dx%d, d=%d, error relativo %.6g\n', ...
                    familia,size(c.a,1),size(c.a,2),c.niveles,err);
            elseif strcmp(c.filtro,'daub4') && size(c.a,1)==49
                assert(isequal(size(local.im{1}),[48 64]));
            end
        end
        resumen.(familia)=struct('casos',numel(casos),'mapas',mapas, ...
            'coeficientes',peor(1),'mapa',peor(2),'sintesis',peor(3),'suma',peor(4));
        disp(resumen.(familia))
    end
end

function casos=crearCasos()
    bordes={'circular','reflect1','reflect2','qreflect2','repeat','zero','extend','dont-compute'};
    % Filas, columnas, niveles, filtro. Para todos los modos de borde.
    tabla={48,64,1,'daub4'; 49,65,1,'daub4'; 49,65,2,'qmf9'; ...
        64,80,2,'daub4'; 1,96,2,'daub4'; 97,1,2,'qmf9'};
    casos={};
    for j=1:numel(bordes)
        for i=1:size(tabla,1)
            identidad=strcmp(bordes{j},'circular') && ismember(i,[1 4 5]);
            casos{end+1}=caso(tabla{i,:},bordes{j},identidad); %#ok<AGROW>
        end
    end
    casos{end+1}=caso(128,160,5,'daub4','circular',true);
    % La extensión es explícita. Los índices originales de Daubechies
    % no distinguen una longitud par de la impar inmediatamente superior.
    c=caso(49,65,2,'daub4','circular',true);
    tam=2^c.niveles*ceil(size(c.a)/2^c.niveles);
    c.entrada=c.a(min(1:tam(1),end),min(1:tam(2),end));
    casos{end+1}=c;
end

function c=caso(m,n,niveles,filtro,borde,identidad)
    [x,y]=meshgrid(1:n,1:m);
    a=cos(.4*x+.26*y)+.6*(-1).^(x+y)+.3*(x>n/2);
    c=struct('a',a,'entrada',a,'niveles',niveles,'filtro',filtro, ...
        'borde',borde,'identidad',identidad);
end

function r=calcular(c)
    [p,ind]=buildWpyr(c.entrada,c.niveles,c.filtro,c.borde);
    r.p=p;
    r.ind=ind;
    args={p,ind,c.filtro,c.borde};
    r.im={reconWpyr(args{:}),reconWpyr(args{:},c.niveles+1), ...
        reconWpyr(args{:},1:c.niveles)};
    if ~isvector(c.entrada)
        for banda=1:3
            r.im{end+1}=reconWpyr(args{:},1:c.niveles,banda);
        end
        assert(distancia(r.im{3},r.im{4}+r.im{5}+r.im{6})<1e-9);
    end
    if c.niveles>1
        r.im{end+1}=reconWpyr(args{:},2);
    end
end

function d=distancia(a,b)
    assert(isequal(size(a),size(b)) && all(isfinite(a(:))) && all(isfinite(b(:))));
    d=max(abs(a(:)-b(:)));
end

function validarRuta(base,esOriginal)
    for f={'buildWpyr','reconWpyr','pyrBand','namedFilter','wpyrHt','modulateFlip'}
        assert(strcmpi(which(f{1}),fullfile(base,[f{1} '.m'])),'Ruta inesperada de %s.',f{1});
    end
    if esOriginal
        base=fullfile(base,'MEX');
        ext=mexext;
    else
        ext='m';
        assert(strcmpi(which('pyrConv'),fullfile(base,'pyrConv.m')));
    end
    for f={'corrDn','upConv'}
        assert(strcmpi(which(f{1}),fullfile(base,[f{1} '.' ext])),'Ruta inesperada de %s.',f{1});
    end
end

function restaurarEntorno(origen,ruta)
    cd(origen);
    path(ruta);
end
