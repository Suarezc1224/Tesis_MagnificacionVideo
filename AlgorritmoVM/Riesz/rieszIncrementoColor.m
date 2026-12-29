function incremento=rieszIncrementoColor(stack,alpha,pasabanda,etapa)
% Fontanari y Oliveira 2021: variar amplitud y residuo, conservar la fase.
if nargin<4, etapa=@(~) []; end
n=size(stack,3);
for j=1:n
    etapa('Descomposicion');
    p=rieszDecompose(stack(:,:,j));
    if j==1
        pind=p.sizes; realBand=zeros(numel(p.coefficients),1,n,'single');
        amplitud=realBand; nb=numel(p.real);
    end
    realBand(:,1,j)=p.coefficients(:);
    etapa('FaseAmplitud');
    for k=1:nb
        a=hypot(p.real{k},hypot(p.x{k},p.y{k}));
        amplitud(pyrBandIndices(pind,k),1,j)=a(:);
    end
end
res=pyrBandIndices(pind,nb+1); bands=1:(res(1)-1);
a=amplitud(bands,:,:);
etapa('FiltradoTemporal');
da=pasabanda(a);
etapa('Amplificacion');
da=max(-a,alpha*da);
realBand(bands,:,:)=da.*(realBand(bands,:,:)./max(a,eps('single')));
etapa('FiltradoTemporal');
residuo=pasabanda(realBand(res,:,:));
etapa('Amplificacion');
realBand(res,:,:)=alpha*residuo;
etapa('Reconstruccion');
incremento=zeros(size(stack),'single');
for j=1:n, incremento(:,:,j)=reconNewPyr(realBand(:,1,j),pind); end
end
