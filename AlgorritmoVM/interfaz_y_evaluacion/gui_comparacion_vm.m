function fig=gui_comparacion_vm(visibilidad,csv)
% Comparador local. Un MP4 por escena, sin cuatro relojes de reproducción.
    if nargin<1, visibilidad='on'; end
    raiz=fileparts(fileparts(fileparts(mfilename('fullpath'))));
    if nargin<2
        for lote=["Mediciones3","Mediciones2","Mediciones1"]
            csv=fullfile(raiz,'Data',char(lote),'AlgorritmoVM','Comparacion_VM.csv');
            if isfile(csv), break; end
        end
    end
    lector=[]; cuadro=1; n=1; reloj=[]; inicio=1; datos=[]; filas=[]; carpeta='';
    azul=[.04 .21 .34]; fondo=[.95 .97 .985]; blanco=[1 1 1];
    fig=uifigure('Name','AlgorritmoVM | Comparación y costo computacional', ...
        'Position',[30 45 1260 810],'Visible',visibilidad,'Color',fondo);
    if strcmp(visibilidad,'on'), fig.WindowState='maximized'; end
    grilla=uigridlayout(fig,[3 2],'RowHeight',{56,'1x',158}, ...
        'ColumnWidth',{'1.14x','1x'},'BackgroundColor',fondo);
    cab=uigridlayout(grilla,[1 4],'ColumnWidth',{170,'1x',115,155},'BackgroundColor',azul);
    cab.Layout.Column=[1 2];
    uilabel(cab,'Text','Comparar métodos','FontColor',blanco,'FontSize',17,'FontWeight','bold');
    escenas=uidropdown(cab,'Tag','EscenaVM','Items',{'Abra Comparacion_VM.csv'}, ...
        'Enable','off','ValueChangedFcn',@cambiar);
    uibutton(cab,'Text','Abrir CSV','ButtonPushedFcn',@abrir);
    uibutton(cab,'Text','Procesar otro video','ButtonPushedFcn',@nuevo);
    izq=uigridlayout(grilla,[3 1],'RowHeight',{30,'1x',42},'BackgroundColor',blanco);
    info=uilabel(izq,'Text','Seleccione una comparación o procese un video.', ...
        'FontColor',azul,'FontWeight','bold','HorizontalAlignment','center');
    imagen=uiimage(izq,'ScaleMethod','fit','Tag','MosaicoVM');
    barra=uigridlayout(izq,[1 3],'ColumnWidth',{89,'1x',78}, ...
        'Padding',[0 3 0 3],'ColumnSpacing',6,'BackgroundColor',blanco);
    play=uibutton(barra,'Text','Reproducir','Enable','off','Tag','ReproducirVM','ButtonPushedFcn',@alternar);
    linea=vmmBarraReproduccion(barra,@mostrar,@detener);
    ampliar=uibutton(barra,'Text','Ampliar','Tag','AmpliarVideosVM','Enable','off', ...
        'Tooltip','Ver el montaje en pantalla completa', ...
        'ButtonPushedFcn',@(~,~) vmmVistaVideos(fig,grilla,{imagen},{play,linea.panel}));
    der=uigridlayout(grilla,[4 1],'RowHeight',{32,'1x',89,23},'BackgroundColor',blanco);
    opciones=uigridlayout(der,[1 2],'ColumnWidth',{'1x','1x'}, ...
        'Padding',[0 0 0 0],'BackgroundColor',blanco);
    parejas=["EVM" "PVM";"EVM" "Riesz";"PVM" "Riesz"];
    par=uidropdown(opciones,'Items',{'EVM y PVM','EVM y Riesz','PVM y Riesz'}, ...
        'ItemsData',1:3,'Value',3,'Tag','ParejaVM','ValueChangedFcn',@graficar);
    vista=uidropdown(opciones,'Items',{'Tiempo total','Solo cálculo interno'}, ...
        'ItemsData',[1 2],'Tag','AlcanceVM','ValueChangedFcn',@graficar);
    ax=uiaxes(der,'Tag','DiferenciasVM','FontSize',11);
    ax.Toolbar.Visible='off';
    nota=uilabel(der,'Text','','Tag','ExplicacionVM','WordWrap','on','FontColor',azul,'FontSize',13);
    uilabel(der,'Text','Naranja aumenta la diferencia. Verde la compensa. Valores en segundos.', ...
        'FontColor',[.27 .36 .44],'FontSize',11);
    pie=uigridlayout(grilla,[2 1],'RowHeight',{22,'1x'},'BackgroundColor',blanco, ...
        'Padding',[10 6 10 6],'RowSpacing',5);
    pie.Layout.Row=3; pie.Layout.Column=[1 2];
    recursos=uigridlayout(pie,[1 2],'ColumnWidth',{210,'1x'},'Padding',[0 0 0 0],'BackgroundColor',blanco);
    etapasVM=vmmNombresEtapas();
    etapaCosto=uidropdown(recursos,'Tag','EtapaCostoVM','ValueChangedFcn',@mostrarCosto, ...
        'Items',{'Ejecución completa','Lectura','Descomposición','Fase y amplitud','Filtrado temporal', ...
        'Suavizado','Amplificación','Complemento','Reconstrucción','Escritura','Otros'}, ...
        'ItemsData',0:numel(etapasVM),'Value',0,'Enable','off');
    ayudaCosto=uilabel(recursos,'Text','RAM del proceso en MiB', ...
        'FontWeight','bold','FontColor',azul);
    tabla=uitable(pie,'RowName',{},'Tag','CostosVM','ColumnSortable',false, ...
        'ColumnName',{'Método','Total (s)','Cálculo (s)','FPS','R','CPU (%)','CPU (s)', ...
        'RAM inicial','RAM máx.','Δ RAM','Clasificación'}, ...
        'ColumnWidth',{75,74,83,60,54,72,72,88,84,74,'auto'});
    cabeceraTotal=tabla.ColumnName;
    anchosTotal=tabla.ColumnWidth;
    timerVM=timer('ExecutionMode','fixedSpacing','Period',.03,'BusyMode','drop', ...
        'TimerFcn',@avanzar,'Name','ReproductorComparacionVM');
    fig.DeleteFcn=@liberar;
    if isfile(csv), cargar(csv); end

    function abrir(~,~)
        detener();
        [archivo,ruta]=uigetfile('*.csv','Elija el consolidado o un CSV de la carpeta Casos');
        if ~isequal(archivo,0), cargar(fullfile(ruta,archivo)); end
    end
    function cargar(ruta)
        detener();
        try
            nueva=readtable(ruta,'TextType','string','Encoding','UTF-8');
            base=fileparts(ruta);
            if height(nueva)==1
                [casos,codigo]=fileparts(base);
                assert(nueva.Escena==string(codigo),'Seleccione un CSV dentro de la carpeta de su escena.');
                metodos=["EVM","PVM","Riesz"];
                trio=cell(3,1);
                for k=1:3
                    archivo=fullfile(base,string(codigo)+"_"+metodos(k)+".csv");
                    assert(isfile(archivo),'Falta el archivo %s.',archivo);
                    trio{k}=readtable(archivo,'TextType','string','Encoding','UTF-8');
                    assert(height(trio{k})==1 && trio{k}.Escena==string(codigo) && ...
                        trio{k}.Algoritmo==metodos(k) && trio{k}.Video==nueva.Video, ...
                        'Los CSV de la escena no coinciden.');
                end
                nueva=vertcat(trio{:});
                base=fileparts(casos);
            end
            lista=unique(nueva.Escena,'stable');
            nombres=strings(size(lista));
            for j=1:numel(lista)
                grupo=nueva(nueva.Escena==lista(j),:);
                assert(height(grupo)==3 && numel(unique(grupo.Comparativo))==1 && ...
                    all(ismember(["EVM","PVM","Riesz"],grupo.Algoritmo)) && ...
                    all(grupo.Cuadros_Entrada==grupo.Numero_Cuadros) && ...
                    all(grupo.Complemento=="No"),'Se requieren tres métodos base por escena.');
                nombres(j)=lista(j)+"   /   "+grupo.Descripcion(1);
            end
            assert(~isempty(lista),'El CSV está vacío.');
            datos=nueva; carpeta=base;
            etapaCosto.Value=0;
            etapaCosto.Enable=matlab.lang.OnOffSwitchState(ismember('Visitas_Otros',nueva.Properties.VariableNames));
            escenas.ItemsData=[]; escenas.Items=cellstr(nombres);
            escenas.ItemsData=cellstr(lista); escenas.Value=char(lista(1)); escenas.Enable='on';
            cambiar();
        catch err
            uialert(fig,err.message,'No se pudo leer la comparación');
        end
    end
    function cambiar(~,~)
        detener(); lector=[]; play.Enable='off'; ampliar.Enable='off';
        imagen.ImageSource=''; cuadro=0; linea.configurar(0,1);
        filas=datos(datos.Escena==string(escenas.Value),:);
        f=filas(1,:);
        modo=f.Tipo_Magnificacion;
        if modo=="Color" && ismember('Parametros',f.Properties.VariableNames)
            p=jsondecode(f.Parametros);
            if isfield(p,'Canales'), modo=modo+" "+p.Canales; end
        end
        info.Text=sprintf('%s   ·   %s px   ·   %g fps   ·   %g a %g Hz   ·   Alfa %g', ...
            modo,f.Resolucion,f.FPS_Reproduccion,f.Desde_Hz,f.Hasta_Hz,f.Alfa);
        if ismember('Filtro_Temporal',f.Properties.VariableNames) && startsWith(string(f.Filtro_Temporal),"Común")
            filtros=string(filas.Filtro_Temporal);
            if all(filtros==filtros(1))
                info.Text=[info.Text '   ·   ' char(f.Filtro_Temporal)];
            else
                info.Text=[info.Text '   ·   EVM/PVM ' char(erase(filtros(1),"Común · ")) ...
                    '   ·   Riesz ' char(filtros(filas.Algoritmo=="Riesz"))];
            end
        end
        mostrarCosto();
        graficar();
        ruta=fullfile(carpeta,f.Comparativo);
        if ~isfile(ruta), info.Text="Falta el montaje "+f.Comparativo; return; end
        lector=VideoReader(char(ruta));
        n=f.Numero_Cuadros;
        linea.configurar(n,lector.FrameRate); play.Enable='on';
        mostrar(1);
        ampliar.Enable='on';
    end
    function mostrarCosto(~,~)
        if etapaCosto.Value==0
            ayudaCosto.Text='RAM del proceso en MiB    /    R = tiempo de proceso ÷ duración del clip';
            numeros=filas{:,{'Tiempo_Procesamiento_s','Calculo_interno_s','FPS_Procesamiento','Factor_R', ...
                'CPU_Promedio_pct','Tiempo_CPU_s','RAM_Inicial_MiB','RAM_Maxima_MiB','RAM_Incremental_MiB'}};
            tabla.ColumnName=cabeceraTotal;
            tabla.ColumnWidth=anchosTotal;
            tabla.Data=[cellstr(filas.Algoritmo) num2cell(round(numeros,2)) cellstr(filas.Clasificacion_Operativa)];
            return
        end
        ayudaCosto.Text='RAM residente en MiB    /    Aumento máximo dentro de una visita    /    — sin dato';
        e=vmmTablaEtapas(filas);
        e=e(e.Etapa==string(etapasVM{etapaCosto.Value}),:);
        numeros=e{:,{'Segundos','Porcentaje','CPU_Promedio_pct','Tiempo_CPU_s','RAM_PrimeraEntrada_MiB', ...
            'RAM_Maxima_MiB','RAM_AumentoMaximoVisita_MiB','Muestras_RAM','Visitas'}};
        valores=num2cell(round(numeros,3));
        valores(isnan(numeros))={'—'};
        tabla.ColumnName={'Método','Tiempo (s)','% del total','CPU (%)','CPU (s)','RAM al entrar', ...
            'RAM máx.','Aumento máx.','Muestras RAM','Visitas'};
        tabla.ColumnWidth={80,88,90,82,80,110,95,115,106,94};
        tabla.Data=[cellstr(e.Algoritmo) valores];
    end
    function graficar(~,~)
        if isempty(filas), return; end
        [d,nota.Text]=vmmContrasteVM(filas,parejas(par.Value,:),vista.Value==2);
        cla(ax);
        y=d.Delta_s;
        b=barh(ax,y,.64,'FaceColor','flat','EdgeColor','none');
        b.CData=repmat([.81 .31 .12],height(d),1);
        b.CData(y<0,:)=repmat([.01 .48 .40],nnz(y<0),1);
        limite=max(.01,max(abs(y)))*1.43;
        ax.XLim=[-limite limite]; ax.YLim=[.4 height(d)+.6]; ax.YDir='reverse';
        ax.YTick=1:height(d); ax.YTickLabel=d.Etapa; ax.XGrid='on';
        title(ax,sprintf('%s menos %s  (s)',d.Properties.VariableNames{2:3}),'Color',azul);
        for k=1:height(d)
            lado='left'; signo=1;
            if y(k)<0, lado='right'; signo=-1; end
            if y(k)==0, continue; end
            text(ax,y(k)+signo*.025*limite,k,sprintf('%+.3g',y(k)), ...
                'HorizontalAlignment',lado,'FontSize',10,'Color',azul);
        end
    end
    function mostrar(k)
        if k==cuadro+1 && hasFrame(lector), img=readFrame(lector);
        else, img=read(lector,k); end
        imagen.ImageSource=img;
        cuadro=k; linea.mostrar(k);
    end
    function alternar(~,~)
        if strcmp(timerVM.Running,'on'), detener(); return; end
        if cuadro>=n, mostrar(1); end
        inicio=cuadro; reloj=tic; play.Text='Pausar'; start(timerVM);
    end
    function avanzar(~,~)
        if ~isvalid(fig) || isempty(lector) || ~strcmp(timerVM.Running,'on'), return; end
        k=min(n,inicio+floor(toc(reloj)*lector.FrameRate));
        if k>cuadro, mostrar(k); end
        if k>=n, detener(); end
    end
    function detener()
        if strcmp(timerVM.Running,'on'), stop(timerVM); end
        play.Text='Reproducir';
    end
    function liberar(~,~)
        stop(timerVM); delete(timerVM); lector=[];
    end
    function nuevo(~,~)
        detener();
        [vid,ruta]=uigetfile({'*.mp4;*.avi;*.mov;*.m4v','Videos'},'Seleccione el original');
        if isequal(vid,0), return; end
        ajustes=inputdlg({'Modo (Movimiento, Color para I/Q o Intensidad para Y)','Alfa', ...
            'Frecuencia inferior (Hz)','Frecuencia superior (Hz)','Tipo (Real o Sintética)'}, ...
            'Tres métodos a los fps del archivo',1,{'Movimiento','10','1','3','Real'});
        if isempty(ajustes), return; end
        destino=uigetdir(raiz,'Carpeta para la nueva comparación');
        if isequal(destino,0), return; end
        progreso=uiprogressdlg(fig,'Title','Procesando tres métodos','Indeterminate','on');
        try
            rutaCSV=vmmCompararVideo(fullfile(ruta,vid),ajustes{1},str2double(ajustes{2}), ...
                str2double(ajustes(3:4)),destino,@mensaje,ajustes{5});
            close(progreso); cargar(rutaCSV);
        catch err
            close(progreso); uialert(fig,err.message,'No se completó la comparación');
        end
        function mensaje(txt)
            progreso.Message=txt; drawnow;
        end
    end
end
