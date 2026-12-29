function entradasFPS()
d=fullfile(pwd,'Data','resultados','SinteticosFPS');
plan=readtable(fullfile(d,'plan.csv'),'TextType','string');
assert(height(plan)==26);
for i=find(ismember(plan.nombre,["O01_Vibracion_Circulo","O02_Vibracion_Cuadrado","O05_Color_Circulo","O06_Color_Cuadrado"]))'
    f=table2struct(plan(i,:));
    destino=fullfile(d,f.nombre,string(f.fs));
    if ~isfolder(destino), mkdir(destino); end
    marca=fullfile(destino,'Entrada.json');
    if ~isfile(marca)
        medirFPS(fullfile(pwd,'Data',f.ruta),f,f.periodo,marca);
    end
end
end
