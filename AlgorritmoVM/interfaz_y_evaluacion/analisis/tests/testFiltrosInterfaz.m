function testFiltrosInterfaz()
% Comprueba los selectores y los parámetros que ve el usuario sin abrir videos.
    fig = iniciar_vm('procesar','off');
    cerrar = onCleanup(@() delete(fig)); %#ok<NASGU>
    evm = findall(fig, 'Type', 'uitab', 'Title', 'EVM · Intensidad');
    pvm = findall(fig, 'Type', 'uitab', 'Title', 'PVM · Fase');
    riesz = findall(fig, 'Type', 'uitab', 'Title', 'Riesz · Pirámide');
    temporal = findall(evm, 'Type', 'uidropdown','Value','Butterworth');
    for opcion = temporal.Items
        temporal.Value = opcion{1};
        temporal.ValueChangedFcn(temporal, []);
        iir = strcmp(temporal.Value, 'IIR');
        assert(esVisible(evm, 'r1 (IIR)') == iir);
        assert(esVisible(evm, 'f_low (Hz)') == ~iir);
    end
    etiqueta = findall(pvm, 'Type', 'uilabel', 'Text', 'Filtro o variante');
    metodo = findall(etiqueta.Parent, 'Type', 'uidropdown','Visible','on');
    assert(numel(metodo.ItemsData) == 6);
    for k = 1:numel(metodo.ItemsData)
        metodo.Value = metodo.ItemsData{k};
        metodo.ValueChangedFcn(metodo, []);
        assert(esVisible(pvm, 'Radio GF (px)') == strcmp(metodo.Value,'Phase-Based + Guided Filter'));
        assert(esVisible(pvm, 'Radio GDGIF') == strcmp(metodo.Value,'Phase-Based + GDGIF'));
        assert(esVisible(pvm, 'OMP átomos') == strcmp(metodo.Value,'Handheld Phase (RGOMP)'));
        assert(esVisible(pvm, 'Filtro temporal') == startsWith(metodo.Value,'Phase-Based'));
    end
    assert(esVisible(riesz, 'Butterworth pasabanda'));
    assert(esVisible(riesz, 'σ espacial (px)'));
    for panel = [evm riesz]
        toggle = findall(panel,'Type','uicheckbox','Text','Guided Filter 2D');
        assert(isscalar(toggle) && ~toggle.Value);
        assert(toggle.Layout.Row == 1 && strcmp(toggle.Visible,'on'));
        for activo = [false true false]
            toggle.Value = activo;
            toggle.ValueChangedFcn(toggle,[]);
            assert(esVisible(panel,'Radio GF (px)') == activo);
            assert(esVisible(panel,'ε GF') == activo);
        end
    end
    for panel = [evm pvm riesz]
        modo = findall(panel,'Tag','ModoMagnificacion');
        assert(strcmp(modo.Value,'Movimiento'));
        modo.Value='Color';
        modo.ValueChangedFcn(modo,[]);
        selector = findall(panel,'Tag','MetodoColor');
        assert(strcmp(selector.Visible,'on') && strcmp(selector.Value,'IdealIQ'));
        if panel ~= evm, assert(~esVisible(panel,'σ espacial (px)')); end
        opciones = {'IdealIQ','GuidedIQ','IdealY','GuidedY'};
        if panel == evm
            opciones = [opciones,{'BVMFY','JerkAwareY'}];
        end
        assert(isequal(selector.ItemsData,opciones));
        for k = 1:numel(opciones)
            selector.Value = opciones{k};
            selector.ValueChangedFcn(selector,[]);
            guiado = startsWith(selector.Value,'Guided');
            assert(esVisible(panel,'Radio GF (px)') == guiado);
            assert(esVisible(panel,'ε GF') == guiado);
            if panel == evm
                especial = ismember(selector.Value,{'BVMFY','JerkAwareY'});
                assert(esVisible(panel,'Objetivo (Hz)') == especial);
                assert(esVisible(panel,'f_low (Hz)') == ~especial);
                assert(esVisible(panel,'ε de Y') == strcmp(selector.Value,'BVMFY'));
                assert(esVisible(panel,'β Jerk-Aware') == strcmp(selector.Value,'JerkAwareY'));
            end
        end
        if panel == pvm, assert(~esVisible(panel,'OMP átomos')); end
        modo.Value='Movimiento';
        modo.ValueChangedFcn(modo,[]);
        assert(strcmp(selector.Visible,'off') && ~esVisible(panel,'Radio GF (px)'));
        if panel == riesz
            assert(esVisible(riesz,'Butterworth pasabanda'));
        elseif panel == evm
            assert(esVisible(evm,'r1 (IIR)') && ~esVisible(evm,'Objetivo (Hz)'));
        else
            assert(strcmp(metodo.Visible,'on') && esVisible(pvm,'OMP átomos'));
        end
    end
    fig.WindowState = 'normal';
    for ancho = [760 1200]
        fig.Position(3) = ancho;
        fig.SizeChangedFcn(fig, []);
        assert(numel(etiqueta.Parent.RowHeight) == 1 + (ancho < 900));
    end
end

function visible = esVisible(panel, texto)
    etiqueta = findall(panel, 'Type', 'uilabel', 'Text', texto);
    assert(isscalar(etiqueta), 'Etiqueta ausente o repetida: %s', texto);
    visible = strcmp(etiqueta.Visible,'on');
end
