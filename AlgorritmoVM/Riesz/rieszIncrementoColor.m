function incremento=rieszIncrementoColor(stack,alpha,pasabanda)
% Fontanari y Oliveira 2021: variar amplitud y residuo, conservar la fase.
n=size(stack,3);
for j=1:n
    p=rieszDecompose(stack(:,:,j));
    if j==1
        pind=p.sizes; realBand=zeros(numel(p.coefficients),1,n,'single');
        amplitud=realBand; nb=numel(p.real);
    end
    realBand(:,1,j)=p.coefficients(:);
    for k=1:nb
        a=hypot(p.real{k},hypot(p.x{k},p.y{k}));
        amplitud(pyrBandIndices(pind,k),1,j)=a(:);
    end
end
res=pyrBandIndices(pind,nb+1); bands=1:(res(1)-1);
a=amplitud(bands,:,:); da=max(-a,alpha*pasabanda(a));
realBand(bands,:,:)=da.*(realBand(bands,:,:)./max(a,eps('single')));
realBand(res,:,:)=alpha*pasabanda(realBand(res,:,:));
incremento=zeros(size(stack),'single');
for j=1:n, incremento(:,:,j)=reconNewPyr(realBand(:,1,j),pind); end
end
