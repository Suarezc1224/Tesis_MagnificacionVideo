function procesarControlFPS()
% Solo los ocho MJ2 verificados. No consulta PAUSA del lote previo.
root=fullfile(pwd,'AlgorritmoVM');
addpath(fullfile(root,'interfaz_y_evaluacion'));
base=fullfile(pwd,'Data','resultados','SinteticosFPSControl');
plan=readtable(fullfile(base,'plan.csv'),'TextType','string');
escenas=["O01_Vibracion_Circulo","O02_Vibracion_Cuadrado","O05_Color_Circulo","O06_Color_Cuadrado"];
assert(isequal(plan.nombre,repelem(escenas(:),2)) && isequal(plan.fs,repmat([30;1000],4,1)));
assert(all(plan.n==10*plan.fs) && all(plan.alto==400 & plan.ancho==400));
assert(isequal(plan.periodo,[300;500;300;500;300;2500;300;2500]));
assert(isequal(plan.f0,[2;2;2;2;1.2;1.2;1.2;1.2]));
assert(isequal(plan.baja,[1;1;1;1;.9;.9;.9;.9]) && isequal(plan.alta,[3;3;3;3;2.3;2.3;2.3;2.3]));
assert(all(startsWith(plan.ruta,'Originales/Sinteticos/FPSControl/')) && all(endsWith(plan.ruta,'.mj2')));
assert(isfile(getenv('SINT_PY')));
metodos=["EVM","PVM","Riesz"];
puntos=["buildLpyr","FIRWindowBP","rieszProcessAlphas"];
for i=1:3
    configurar_vm(char(metodos(i)));
    disp(which(char(puntos(i)),'-all'));
    assert(startsWith(which(char(puntos(i))),root));
end
fprintf('Color %s\n',which('magnificarColorPiramide'));
assert(startsWith(which('magnificarColorPiramide'),root));
for i=1:8
    f=table2struct(plan(i,:)); f.control=true;
    dirCaso=fullfile(base,f.nombre,string(f.fs));
    origen=jsondecode(fileread(fullfile(dirCaso,'origen.json')));
    ruta=fullfile(pwd,'Data',f.ruta);
    info=dir(ruta);
    assert(strcmp(origen.archivo,f.ruta) && origen.bytes==info.bytes && origen.periodo==f.periodo);
    assert(origen.cuadros==f.n && origen.error_max==0 && origen.fps==f.fs);
    assert(f.fs==30 || origen.comunes==100);
    marca=fullfile(dirCaso,'Entrada.json');
    if ~isfile(marca), medirFPS(ruta,f,f.periodo,marca); end
    r=jsondecode(fileread(marca));
    assert(r.bytes==info.bytes && r.cuadros==f.n && strcmp(r.archivo,ruta));
    if f.fs==30
        comunes=r.comunes;
    else
        assert(isequal(r.comunes,comunes),'Señales distintas en muestras simultáneas.');
    end
end
pendientes=0;
for i=1:4
    for metodo=metodos
        if isfile(fullfile(base,'PAUSA')), disp('Pausa solicitada para control.'); return; end
        try
            tareaFPS(i,metodo,true);
            fprintf('GRUPO VALIDADO %s %s %s\n',escenas(i),metodo,string(datetime('now')));
        catch err
            fprintf(2,'PENDIENTE %s %s\n%s\n',escenas(i),metodo,getReport(err,'extended','hyperlinks','off'));
            if double(java.io.File(tempdir).getUsableSpace())<5e9, rethrow(err); end
            pendientes=pendientes+1;
        end
    end
end
assert(pendientes==0,'Revisar grupos pendientes.');
fprintf('Fin de las 72 salidas %s\n',string(datetime('now')));
end
