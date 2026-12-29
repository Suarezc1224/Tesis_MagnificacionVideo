function [analizar,sintetizar]=pvmBandasY16(sz)
% Mismas bandas y normalización que pvmIncrementoColor, cuadro a cuadro.
levels=max(1,floor(log2(min(sz)))-3);
[filters,index]=getFilterIDX(getFilters(sz,2.^(0:-1:-levels),4));
nf=numel(filters);
iy=cell(nf,1);ix=iy;iy2=iy;ix2=iy;H=iy;R=iy;
cut=0;
for k=2:nf
    % F después de fftshift, submatriz y después ifftshift en un solo índice.
    iy{k}=ifftshift(index{k,1});ix{k}=ifftshift(index{k,2});
    iy2{k}=mod(iy{k}-1+ceil(sz(1)/2),sz(1))+1;
    ix2{k}=mod(ix{k}-1+ceil(sz(2)/2),sz(2))+1;
    H{k}=ifftshift(single(filters{k}));
    R{k}=cut+(1:numel(H{k}));cut=cut+numel(H{k});
end
analizar=@descomponer;sintetizar=@reconstruir;
    function [amp,u,nb]=descomponer(im)
        F=fft2(im);amp=zeros(cut,1,'single');
        if nargout>=2,u=complex(ones(cut,1,'single'));end
        nb=cut-numel(H{nf});
        for m=2:nf
            b=ifft2(F(iy2{m},ix2{m}).*H{m});
            if m==nf
                amp(R{m})=real(b(:));
            else
                magn=abs(b(:));amp(R{m})=magn;
                if nargout>=2, u(R{m})=2*(b(:)./max(magn,eps('single')));end
            end
        end
    end
    function a=reconstruir(d)
        D=complex(zeros(sz,'single'));
        for m=2:nf
            y=iy2{m};x=ix2{m};
            D(y,x)=D(y,x)+H{m}.*fft2(reshape(d(R{m}),size(H{m})));
        end
        a=real(ifft2(D));
    end
end
