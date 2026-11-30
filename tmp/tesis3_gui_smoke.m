root='C:/Users/joels/OneDrive/Escritorio/Tesis_MagnificacionVideo';
target=fullfile(root,'tmp','tesis3_qa');
if ~isfolder(target), mkdir(target); end
for variant={'Filtros','Evaluacion'}
    addpath(fullfile(root,'Tesis3',variant{1},'codigo'),'-begin');
    clear gui_magnification;
    f=gui_magnification('off');
    f.WindowState='normal'; f.Position=[30 30 1180 640];
    f.Visible='on'; pause(1);
    drawnow;
    drops=findall(f,'-isa','matlab.ui.control.DropDown');
    found=false;
    for k=1:numel(drops)
        if any(strcmp(drops(k).Items,'Phase-Based + GDGIF'))
            drops(k).Value='Phase-Based + GDGIF';
            callback=drops(k).ValueChangedFcn; callback(drops(k),[]);
            found=true;
        end
    end
    assert(found,'La opcion GDGIF no esta disponible.');
    groups=findall(f,'-isa','matlab.ui.container.TabGroup');
    groups(1).SelectedTab=groups(1).Children(2);
    drawnow;
    exportapp(f,fullfile(target,[variant{1} '_interfaz.png']));
    close(f);
    fprintf('GUI_%s_PASSED\n',variant{1});
end
addpath(fullfile(root,'Tesis3','Evaluacion','codigo'),'-begin');
f=gui_evaluacion_videos('on'); f.Position=[30 30 1180 640]; pause(1); drawnow;
exportapp(f,fullfile(target,'evaluador_interfaz.png'));
close(f);
fprintf('GUI_EVALUATOR_PASSED\n');
