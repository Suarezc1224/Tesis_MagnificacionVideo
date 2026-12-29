function incremento=pvmIncrementoColor(stack,alpha,pasabanda,etapa)
% Wadhwa 2013: incrementar amplitudes de la pirámide y el residuo firmado.
if nargin<4, etapa=@(~) []; end
etapa('Descomposicion');
[h,w,~]=size(stack); levels=max(1,floor(log2(min(h,w)))-3);
[filt,idx]=getFilterIDX(getFilters([h w],2.^(0:-1:-levels),4));
ft=@(x) fftshift(fftshift(fft2(x),1),2);
invft=@(x) ifft2(ifftshift(ifftshift(x,1),2));
F=ft(stack); D=zeros(size(F),'like',F);
for k=2:numel(filt)
    etapa('Descomposicion');
    iy=idx{k,1}; ix=idx{k,2}; H=single(filt{k});
    c=invft(F(iy,ix,:).*H);
    if k==numel(filt)
        etapa('FiltradoTemporal');
        d=pasabanda(real(c));
        etapa('Amplificacion');
        d=alpha*d;
    else
        etapa('FaseAmplitud');
        a=abs(c);
        etapa('FiltradoTemporal');
        da=pasabanda(a);
        etapa('Amplificacion');
        da=max(-a,alpha*da);
        d=2*da.*(c./max(a,eps('single')));
    end
    etapa('Reconstruccion');
    D(iy,ix,:)=D(iy,ix,:)+H.*ft(d);
end
incremento=real(invft(D));
end
