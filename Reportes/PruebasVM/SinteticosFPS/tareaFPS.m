function tareaFPS(indice,metodo,control)
% Una escena, una familia, ambas tasas. Nunca se sustituye un AVI publicado.
if nargin<3, control=false; end
metodo=string(metodo);
local=fileparts(mfilename('fullpath'));
root=fullfile(pwd,'AlgorritmoVM');
addpath(fullfile(root,'interfaz_y_evaluacion'));
configurar_vm(char(metodo));
coleccion='SinteticosFPS'; accion='cerrar';
if control, coleccion='SinteticosFPSControl'; accion='cerrar-control'; end
d=fullfile(pwd,'Data','resultados',coleccion);
p=readtable(fullfile(d,'plan.csv'),'TextType','string');
py=getenv('SINT_PY'); assert(isfile(py),'Falta SINT_PY');
assert(startsWith(which('configurar_vm'),root));
for i=2*indice-1:2*indice
    f=table2struct(p(i,:));
    f.control=control;
    carpeta=fullfile(d,f.nombre,string(f.fs));
    assert(isfile(fullfile(carpeta,'Entrada.json')),'Falta lectura de entrada.');
    fuente=fullfile(pwd,'Data',f.ruta);
    alphas=[5 10 20];
    base=fullfile(carpeta,metodo+"_a"+string(alphas));
    videos=base+".avi";
    marcas=base+".json";
    series=base+"_RGB8.mat";
    periodo=f.periodo;
    if metodo=="Riesz" && f.modo=="Movimiento", periodo=f.n; end
    pendientes=~isfile(videos);
    fprintf('%s | %s %s %d fps | %d alfas pendientes\n',string(datetime('now')), ...
        f.nombre,metodo,f.fs,nnz(pendientes));
    if any(pendientes)
        if metodo=="PVM" && f.modo=="Movimiento" && periodo==10000
            minimo=42e9;
        else
            minimo=5e9;
        end
        assert(double(java.io.File(tempdir).getUsableSpace())>minimo,'Espacio insuficiente para el grupo.');
        ids=find(pendientes);
        nombre=string(tempname(carpeta));
        archivos=nombre+"_"+metodo+"_a"+string(alphas(ids))+"_trabajo.avi";
        assert(~any(isfile(archivos)));
        if control
            assert(~any(isfile(series(ids))));
            [f.medirRGB,lectura]=captura(f.nombre,periodo,alphas);
        end
        reloj=tic;
        if f.modo~="Movimiento"
            colorFPS(f,fuente,archivos,alphas(ids),metodo);
        elseif metodo=="EVM"
            evmFPS(f,fuente,archivos,alphas(ids));
        elseif metodo=="PVM"
            pvmFPS(f,fuente,archivos,alphas(ids));
        else
            assert(metodo=="Riesz");
            rieszFPS(f,fuente,archivos,alphas(ids));
        end
        fprintf('Grupo calculado en %.2f s, sin verificación\n',toc(reloj));
        for j=1:numel(ids)
            if f.fs==1000
                cmd=sprintf('"%s" -B "%s" %s "%s" %d %d',py,fullfile(local,'avi.py'),accion,archivos(j),periodo,f.n);
                [estado,mensaje]=system(cmd);
                assert(estado==0,'Control de índices fallido: %s',mensaje);
            end
            assert(~isfile(videos(ids(j))));
            if control
                val=lectura(ids(j)); %#ok<NASGU>
                save(series(ids(j)),'val','-v7');
            end
            movefile(archivos(j),videos(ids(j)));
        end
    end
    for a=1:3
        if ~isfile(marcas(a))
            if control
                s=load(series(a),'val');
                medirFPS(videos(a),f,periodo,marcas(a),s.val);
            else
                medirFPS(videos(a),f,periodo,marcas(a));
            end
        else
            r=jsondecode(fileread(marcas(a))); info=dir(videos(a));
            assert(r.bytes==info.bytes && r.cuadros==f.n);
        end
    end
end
end

function [registrar,leer]=captura(nombre,periodo,alphas)
observar=observadorFPS(nombre);
datos=zeros(periodo,3,numel(alphas)); cuenta=zeros(size(alphas));
registrar=@anotar; leer=@extraer;
    function anotar(rgb,alpha)
        k=find(alphas==alpha);
        assert(isscalar(k) && cuenta(k)<periodo && isa(rgb,'uint8'));
        cuenta(k)=cuenta(k)+1;
        datos(cuenta(k),:,k)=observar(rgb);
    end
    function val=extraer(k)
        assert(cuenta(k)==periodo && all(isfinite(datos(:,:,k)),'all'));
        val=datos(:,:,k);
    end
end
