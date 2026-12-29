function [s,calidad,limite]=senal_vertical(y)
% ROI de 64 x 64. Correlación de la derivada vertical contra la media temporal.
% La plantilla para cada clip se centra al retirar la tendencia de la serie.
y=double(y);
g=diff(y,1,1); ref=mean(g,3);
r=8:56; guia=ref(r,:); guia=guia(:)-mean(guia(:));
d=-6:6; corr=zeros(length(d),size(y,3));
for i=1:numel(d)
    a=reshape(g(r+d(i),:,:),[],size(g,3)); a=a-mean(a,1);
    corr(i,:)=(guia'*a)./max(eps,norm(guia)*sqrt(sum(a.^2,1)));
end
[p,k]=max(corr,[],1); limite=nnz(k==1 | k==length(d));
k=max(2,min(length(d)-1,k)); idx=sub2ind(size(corr),k,1:numel(k));
iz=corr(idx-1); de=corr(idx+1); centro=corr(idx);
s=d(k)+max(-.5,min(.5,.5*(de-iz)./max(eps,2*centro-de-iz)));
s=s(:); calidad=min(p);
end
