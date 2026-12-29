function rieszColorBloques(pila,alpha,pasabanda,etapa)
% Filtrar amplitudes y residuo firmado con el mismo eje temporal global.
for j=1:pila.n
    etapa('Descomposicion');
    p=rieszDecompose(pila.leer(j));
    if j==1
        pind=p.sizes; nb=numel(p.real);
        res=pyrBandIndices(pind,nb+1); bands=1:res(1)-1;
        forma=[numel(p.coefficients) 1];
        senal=vmPilaRGB(forma,'single',false,pila.bytes);
        amplitud=vmPilaRGB(forma,'single',false,pila.bytes);
        reales=vmPilaRGB(forma,'single',false,pila.bytes);
    end
    r=single(p.coefficients(:));
    reales.guardar(j,r);
    etapa('FaseAmplitud');
    for k=1:nb
        a=hypot(p.real{k},hypot(p.x{k},p.y{k}));
        r(pyrBandIndices(pind,k))=a(:);
    end
    amplitud.guardar(j,r);
    senal.guardar(j,r);
end
etapa('FiltradoTemporal');
senal.filtrar(pasabanda);
for j=1:pila.n
    etapa('Amplificacion');
    a=amplitud.leer(j); r=reales.leer(j); d=senal.leer(j);
    da=max(-a(bands),alpha*d(bands));
    r(bands)=da.*(r(bands)./max(a(bands),eps('single')));
    r(res)=alpha*d(res);
    etapa('Reconstruccion');
    pila.guardar(j,reconNewPyr(r,pind));
end
end
