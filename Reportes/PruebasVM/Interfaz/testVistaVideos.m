function testVistaVideos()
% Solo lectura del montaje existente y de los controles, sin magnificar.
configurar_pruebas_vm;
f=iniciar_vm('comparar','off'); cerrar=onCleanup(@() delete(f));
buscar=@(tag) findall(f,'Tag',tag);
m=buscar('MosaicoVM'); s=buscar('CuadroVM');
padre=m.Parent; estado=f.WindowState;
assert(~isempty(m.ImageSource));
s.Value=7; s.ValueChangedFcn(s,[]); previo=m.ImageSource;
pulsar(buscar('AmpliarVideosVM'));
assert(strcmp(f.WindowState,'fullscreen') && ~isequal(m.Parent,padre));
assert(s.Value==7 && isequal(m.ImageSource,previo));
s.Value=12; s.ValueChangedFcn(s,[]);
pulsar(buscar('OcultarVistaVM'));
assert(strcmp(buscar('ControlesVistaVM').Visible,'off'));
f.WindowButtonDownFcn(f,[]);
assert(strcmp(buscar('ControlesVistaVM').Visible,'on'));
tecla(f,'p'); pause(1); tecla(f,'p');
assert(s.Value>12);
pos=s.Value; previo=m.ImageSource;
tecla(f,'escape');
assert(isequal(m.Parent,padre) && s.Value==pos && isequal(m.ImageSource,previo));
assert(strcmp(f.WindowState,estado) && isempty(buscar('VistaVideosVM')));
pulsar(buscar('AmpliarVideosVM')); pulsar(buscar('VolverVistaVM'));
assert(s.Value==pos && isequal(m.Parent,padre));
disp('MOSAICO_AMPLIADO_OK')
clear cerrar
f=iniciar_vm('procesar','off'); cerrar=onCleanup(@() delete(f));
g=findall(f,'Type','uitabgroup'); principal=g.Parent;
for tab=reshape(g.Children,1,[])
    g.SelectedTab=tab;
    boton=findall(tab,'Tag','ReproducirVistaVM');
    abrir=findall(tab,'Tag','AmpliarVideosVM');
    assert(strcmp(abrir.Enable,'off'));
    a=findall(tab,'Tag','PanelVideoVM');
    assert(numel(a)==2);
    for j=1:2
        image(a(j),uint8(ones(12,24,3)*j*60)); axis(a(j),'image'); axis(a(j),'off');
    end
    padres={a(1).Parent,a(2).Parent,boton.Parent};
    % Entrada sola vía callback, sin solicitar archivos al usuario.
    pulsar(abrir);
    assert(isempty(findall(f,'Tag','SeleccionVistaVM')));
    assert(numel(findall(findall(f,'Tag','VistaVideosVM'),'Tag','PanelVideoVM'))==1);
    tecla(f,'escape');
    vmmVistaVideos(f,principal,{a(1),a(2)},{boton});
    modo=findall(f,'Tag','SeleccionVistaVM');
    for j=[2 3 1]
        modo.Value=modo.Items{j}; modo.ValueChangedFcn(modo,[]);
        assert(strcmp(a(1).Parent.Visible,'on')==(j~=3));
        assert(strcmp(a(2).Parent.Visible,'on')==(j~=2));
    end
    tecla(f,'h'); tecla(f,'h'); tecla(f,'escape');
    assert(isequal(a(1).Parent,padres{1}) && isequal(a(2).Parent,padres{2}));
    assert(isequal(boton.Parent,padres{3}) && boton.Layout.Column==2);
    assert(strcmp(principal.Visible,'on') && g.SelectedTab==tab);
end
disp('VISTAS_EVM_PVM_RIESZ_OK')
end

function pulsar(b)
b.ButtonPushedFcn(b,[]);
end
function tecla(f,key)
f.WindowKeyPressFcn(f,struct('Key',key));
end
