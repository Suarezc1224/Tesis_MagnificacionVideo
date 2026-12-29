function loteFPS()
% Una sesión, una familia por vez. Mantener pares ya publicados al reanudar.
d=fullfile(pwd,'Data','resultados','SinteticosFPS');
p=readtable(fullfile(d,'plan.csv'),'TextType','string');
if isfile(fullfile(d,'PAUSA')), disp('Lote detenido'); return; end
escenas=["O01_Vibracion_Circulo","O02_Vibracion_Cuadrado","O05_Color_Circulo","O06_Color_Cuadrado"];
assert(isequal(p.nombre(1:8),repelem(escenas(:),2)));
py=getenv('SINT_PY');
actualizar=sprintf('"%s" -B "%s"',py,fullfile(fileparts(mfilename('fullpath')),'informe.py'));
entradasFPS();
addpath(fullfile(pwd,'AlgorritmoVM','interfaz_y_evaluacion'));
for metodo=["EVM","PVM","Riesz"]
    configurar_vm(char(metodo));
    if metodo=="EVM", disp(which('buildLpyr','-all')); end
    if metodo=="PVM", disp(which('FIRWindowBP','-all')); end
    if metodo=="Riesz", disp(which('rieszProcessAlphas','-all')); end
end
% Alcance confirmado por el usuario. Solo las cuatro escenas de la encuesta.
for i=1:numel(escenas)
    for metodo=["EVM","PVM","Riesz"]
        if isfile(fullfile(d,'PAUSA')), disp('Pausa solicitada'); return; end
        try
            tareaFPS(i,metodo);
        catch err
            fprintf(2,'PENDIENTE %s %s\n%s\n',p.nombre(2*i),metodo,getReport(err,'extended','hyperlinks','off'));
            if double(java.io.File(tempdir).getUsableSpace())<5e9
                rethrow(err)
            end
        end
        estado=system(actualizar);
        if estado~=0, fprintf(2,'Revisar la actualización del informe.\n'); end
    end
end
assert(system([actualizar ' --final'])==0,'Faltan pares o hay errores de verificación.');
end
