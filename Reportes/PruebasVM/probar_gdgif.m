function errores = probar_gdgif()
%PROBAR_GDGIF Referencia directa de las ecuaciones (8)-(11), Yang y Jiang.
    previo=path;
    restaurar=onCleanup(@()path(previo));
    raiz=configurar_pruebas_vm('PVM');
    assert(strcmpi(which('vmmRowGdgif'),fullfile(raiz,'PVM','metodos','common','vmmRowGdgif.m')));
    [x,y]=meshgrid(1:43,1:11);
    u=.005*sin(.7*x+.2*y)+.03*(x>14)+.12*(x>28)+.01*cos(.4*y+1.7*x).*(x>30);
    casos={u,8,1e-4; single(u),8,1e-4; u(:,1:5),8,1e-3; u(2,:),1,1e-5; ...
           u,3,1e-4; ones(5,41)*.4,8,1e-4; single(ones(2,4)*.4),3,1e-4};
    errores=zeros(size(casos,1),2);
    for k=1:size(casos,1)
        entrada=casos{k,1};
        radio=casos{k,2};
        mu=casos{k,3};
        v=vmmRowGdgif(entrada,radio,mu);
        assert(isequal(size(v),size(entrada)) && isa(v,class(entrada)) && all(isfinite(v(:))));
        [publicada,anterior]=directa(double(entrada),radio,mu);
        errores(k,:)=[max(abs(double(v(:))-publicada(:))),max(abs(double(v(:))-anterior(:)))];
        tol=1e-9;
        if isa(v,'single'), tol=1e-6; end
        assert(errores(k,1)<tol,'Diferencia con la ecuación (11) en el caso %d.',k);
        if all(entrada(:)==entrada(1)), assert(isequal(v,entrada)); end
    end
    assert(errores(1,2)>1e-3,'El control no discrimina entre las dos penalizaciones.');
    fprintf('GDGIF, máximos frente a división y producto, respectivamente\n');
    disp(errores);
end

function [publicada,anterior]=directa(u,r,mu)
    ancho=size(u,2);
    media=zeros(size(u)); varGrande=media; varCorta=media;
    columnas=min(ancho,max(1,(1:ancho)'+(-r:r)));
    for j=1:ancho
        ventana=u(:,columnas(j,:));
        corta=ventana(:,r:r+2);
        media(:,j)=mean(ventana,2);
        varGrande(:,j)=mean((ventana-media(:,j)).^2,2);
        varCorta(:,j)=mean((corta-mean(corta,2)).^2,2);
    end
    chi=sqrt(varGrande.*varCorta);
    e=max(1e-12,1e-6*max(chi(:)));
    centro=mean(chi(:));
    argumento=4*(centro-chi)/max(centro-min(chi(:)),e);
    g=1./(1+exp(max(-50,min(50,argumento))));
    peso=zeros(size(u));
    for i=1:numel(chi)
        peso(i)=mean((chi(i)+e)./(chi(:)+e));
    end
    publicada=aplicar(mu./peso);
    anterior=aplicar(mu.*peso);
    function salida=aplicar(lambda)
        a=(varGrande+lambda.*g)./(varGrande+lambda);
        b=media-a.*media;
        salida=zeros(size(u));
        for col=1:ancho
            vecinas=columnas(col,:);
            salida(:,col)=mean(a(:,vecinas).*u(:,col)+b(:,vecinas),2);
        end
    end
end
