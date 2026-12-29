function testFiltrosInterfaz()
% Comprueba los selectores y los parámetros que ve el usuario sin abrir videos.
    fig = iniciar_vm('procesar','off');
    cerrar = onCleanup(@() delete(fig)); %#ok<NASGU>
    evm = findall(fig, 'Type', 'uitab', 'Title', 'EVM · Intensidad');
    pvm = findall(fig, 'Type', 'uitab', 'Title', 'PVM · Fase');
    riesz = findall(fig, 'Type', 'uitab', 'Title', 'Riesz · Pirámide');
    assert(isempty(findall(fig,'Tag','FiltroComun')) && isempty(findall(fig,'Tag','PerfilTemporal')));
    temporal = findall(evm,'Tag','FiltroReferencia');
    assert(strcmp(temporal.Value,'Butterworth') && isequal(temporal.ItemsData,{'Ideal','Butterworth','IIR'}));
    for opcion = temporal.ItemsData
        temporal.Value = opcion{1};
        temporal.ValueChangedFcn(temporal, []);
        iir = strcmp(temporal.Value, 'IIR');
        assert(esVisible(evm, 'r1 (IIR)') == iir);
        assert(esVisible(evm, 'f_low (Hz)') == ~iir);
    end
    metodo=findall(pvm,'Tag','ComplementoPVM');
    referencia=findall(pvm,'Tag','FiltroReferencia');
    assert(strcmp(referencia.Value,'FIRWindowBP'));
    assert(isequal(referencia.ItemsData,{'FIRWindowBP','differenceOfButterworths','differenceOfIIR'}));
    assert(numel(metodo.ItemsData)==6 && strcmp(metodo.Parent.Parent.Title,'Complementos'));
    for k = 1:numel(metodo.ItemsData)
        metodo.Value = metodo.ItemsData{k};
        metodo.ValueChangedFcn(metodo, []);
        assert(esVisible(pvm, 'Radio GF (px)') == strcmp(metodo.Value,'Phase-Based + Guided Filter'));
        assert(esVisible(pvm, 'Radio GDGIF') == strcmp(metodo.Value,'Phase-Based + GDGIF'));
        assert(esVisible(pvm, 'OMP átomos') == strcmp(metodo.Value,'Handheld Phase (RGOMP)'));
        assert(strcmp(referencia.Visible,'on') == startsWith(metodo.Value,'Phase-Based'));
    end
    assert(esVisible(riesz, 'Butterworth pasabanda'));
    assert(esVisible(riesz, 'σ espacial (px)'));
    for panel = [evm riesz]
        toggle = findall(panel,'Type','uicheckbox','Text','Guided Filter 2D');
        assert(isscalar(toggle) && ~toggle.Value);
        assert(strcmp(toggle.Parent.Parent.Title,'Complementos'));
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
        assert(strcmp(selector.Visible,'on') && strcmp(selector.Value,'Base'));
        assert(strcmp(selector.Parent.Parent.Title,'Complementos'));
        assert(esVisible(panel,'Ideal · FFT') && esVisible(panel,'Color · adaptación'));
        canal=findall(panel,'Tag','CanalColor');
        assert(strcmp(canal.Visible,'on') && strcmp(canal.Value,'IQ'));
        if panel ~= evm, assert(~esVisible(panel,'σ espacial (px)')); end
        for ch={'IQ','Y'}
            canal.Value=ch{1}; canal.ValueChangedFcn(canal,[]);
            opciones={'Base','Guided'};
            if panel==evm && strcmp(ch{1},'Y'), opciones=[opciones,{'BVMF','JerkAware'}]; end
            assert(isequal(selector.ItemsData,opciones));
            for k=1:numel(opciones)
                selector.Value=opciones{k}; selector.ValueChangedFcn(selector,[]);
                guiado=strcmp(selector.Value,'Guided');
                assert(esVisible(panel,'Radio GF (px)')==guiado && esVisible(panel,'ε GF')==guiado);
                if panel==evm
                    especial=ismember(selector.Value,{'BVMF','JerkAware'});
                    assert(esVisible(panel,'Objetivo (Hz)')==especial);
                    assert(esVisible(panel,'f_low (Hz)')==~especial);
                    assert(esVisible(panel,'ε de Y')==strcmp(selector.Value,'BVMF'));
                    assert(esVisible(panel,'β Jerk-Aware')==strcmp(selector.Value,'JerkAware'));
                end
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
    metodo.Value=metodo.ItemsData{1}; metodo.ValueChangedFcn(metodo,[]);
    corte=findall(pvm,'Tag','CorteInferior');
    corte.Value=.64;
    corteEvm=findall(evm,'Tag','CorteInferior');
    corteRiesz=findall(riesz,'Tag','CorteInferior');
    assert(corteEvm.Value==.5 && corteRiesz.Value==.8);
    for filtro=referencia.ItemsData
        referencia.Value=filtro{1};
        modo=findall(pvm,'Tag','ModoMagnificacion');
        modo.Value='Color'; modo.ValueChangedFcn(modo,[]);
        assert(strcmp(referencia.Visible,'off') && esVisible(pvm,'Ideal · FFT'));
        modo.Value='Movimiento'; modo.ValueChangedFcn(modo,[]);
        assert(strcmp(referencia.Value,filtro{1}) && corte.Value==.64);
    end
    assert(esVisible(evm,'r1 (IIR)') && strcmp(referencia.Visible,'on'));
    assert(esVisible(riesz,'Butterworth pasabanda'));
    fig.WindowState = 'normal';
    for ancho = [760 1200]
        fig.Position(3) = ancho;
        fig.SizeChangedFcn(fig, []);
        assert(numel(referencia.Parent.ColumnWidth)==6 && numel(metodo.Parent.RowHeight)==2);
    end
end

function visible = esVisible(panel, texto)
    etiqueta = findall(panel, 'Type', 'uilabel', 'Text', texto);
    assert(isscalar(etiqueta), 'Etiqueta ausente o repetida: %s', texto);
    visible = strcmp(etiqueta.Visible,'on');
end
