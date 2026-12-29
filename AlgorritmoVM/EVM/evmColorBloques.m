function evmColorBloques(pila,alpha,fs,filtro,objetivo,parametro,etapa)
% Jerk-Aware normaliza en toda la imagen y todos los cuadros.
rango=[];
if strcmp(filtro,'JerkAware')
    pila.filtrar(@medir);
end
pila.filtrar(@(x) evmIncrementoColor(x,alpha,fs,filtro,objetivo,parametro,etapa,rango));
    function y=medir(x)
        [y,limites]=evmIncrementoColor(x,alpha,fs,filtro,objetivo,parametro,etapa);
        rango=[min([rango limites]) max([rango limites])];
    end
end
