function probarMemoriaRGB()
% Controles de almacenamiento, selección y GUI. Sin grabaciones externas.
prev=path; restaurar=onCleanup(@() path(prev));
configurar_pruebas_vm;
assert(isinf(vmPlanRGB(0,1,0)) && isfinite(vmPlanRGB(0,2^30,0)));
assert(vmPlanRGB(4,1,0)==4*2^20 && isinf(vmPlanRGB(Inf,2^40,0)));
assert(isfinite(vmPlanRGB(0,600*2^20,0)));
try
    vmPlanRGB(1,1,realmax);
    error('Se aceptó espacio insuficiente.');
catch err
    assert(strcmp(err.identifier,'VM:DiscoRGB'));
end
antes=dir(fullfile(tempdir,'*.vmrgb'));
try
    interrumpir()
catch err
    assert(strcmp(err.identifier,'Test:Corte'));
end
despues=dir(fullfile(tempdir,'*.vmrgb'));
assert(isempty(setdiff({despues.name},{antes.name})));
for tipo={'single','double'}
    v=cast(reshape(sin(1:1001),[7 11 13]),tipo{1});
    pila=vmPilaRGB([7 11],tipo{1},true,100);
    for j=1:13, pila.guardar(j,complex(v(:,:,j),-v(:,:,j))); end
    for j=1:13, assert(isequal(pila.leer(j),complex(v(:,:,j),-v(:,:,j)))); end
    clear pila
end
n=49; x=reshape(single(.5+.3*cos((1:20*24*n)*.006)),[20 24 n]);
for filtro={'BVMF','JerkAware'}
    p=vmPilaRGB([20 24],'single',false,77*n*4);
    for j=1:n, p.guardar(j,x(:,:,j)); end
    evmColorBloques(p,4,24,filtro{1},2,.1,@(~) []);
    y=evmIncrementoColor(x,4,24,filtro{1},2,.1);
    for j=1:n, assert(isequal(p.leer(j),y(:,:,j))); end
end
clear p
disp('PILAS_RGB_OK')
fig=iniciar_vm('procesar','off'); cerrar=onCleanup(@() delete(fig));
paneles=findall(fig,'Type','uitab');
assert(numel(paneles)==3);
for panel=reshape(paneles,1,[])
    modo=findall(panel,'Tag','ModoMagnificacion');
    memoria=findall(panel,'Tag','MemoriaRGB');
    fija=findall(panel,'Tag','MemoriaFija');
    assert(strcmp(memoria.Value,'Automática'));
    if startsWith(panel.Title,'EVM')
        assert(strcmp(fija.Visible,'on'));
        f=findall(panel,'Tag','FiltroReferencia');
        f.Value='Ideal'; f.ValueChangedFcn(f,[]);
        assert(strcmp(memoria.Visible,'on'));
    elseif startsWith(panel.Title,'PVM')
        assert(strcmp(memoria.Visible,'on'));
        f=findall(panel,'Tag','ComplementoPVM');
        f.Value=f.ItemsData{4}; f.ValueChangedFcn(f,[]);
        assert(strcmp(fija.Visible,'on') && strcmp(memoria.Visible,'off'));
    else
        assert(strcmp(fija.Visible,'on'));
    end
    modo.Value='Color'; modo.ValueChangedFcn(modo,[]);
    assert(strcmp(memoria.Visible,'on') && strcmp(fija.Visible,'off'));
    memoria.Value=memoria.Items{2};
    modo.Value='Movimiento'; modo.ValueChangedFcn(modo,[]);
    modo.Value='Color'; modo.ValueChangedFcn(modo,[]);
    assert(strcmp(memoria.Value,memoria.Items{2}));
end
disp('INTERFAZ_RGB_OK')
end

function interrumpir()
pila=vmPilaRGB([5 7],'single',false,100);
pila.guardar(1,zeros(5,7));
error('Test:Corte','Interrupción controlada.');
end
