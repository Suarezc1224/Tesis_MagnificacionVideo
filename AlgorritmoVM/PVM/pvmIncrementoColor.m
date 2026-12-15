function incremento=pvmIncrementoColor(stack,alpha,pasabanda)
% Wadhwa 2013: incrementar amplitudes de la pirámide y el residuo firmado.
[h,w,~]=size(stack); levels=max(1,floor(log2(min(h,w)))-3);
[filt,idx]=getFilterIDX(getFilters([h w],2.^(0:-1:-levels),4));
ft=@(x) fftshift(fftshift(fft2(x),1),2);
invft=@(x) ifft2(ifftshift(ifftshift(x,1),2));
F=ft(stack); D=zeros(size(F),'like',F);
for k=2:numel(filt)
    iy=idx{k,1}; ix=idx{k,2}; H=single(filt{k});
    c=invft(F(iy,ix,:).*H);
    if k==numel(filt)
        d=alpha*pasabanda(real(c));
    else
        a=abs(c); da=max(-a,alpha*pasabanda(a));
        d=2*da.*(c./max(a,eps('single')));
    end
    D(iy,ix,:)=D(iy,ix,:)+H.*ft(d);
end
incremento=real(invft(D));
end
