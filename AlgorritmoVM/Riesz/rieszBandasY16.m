function [analizar,sintetizar]=rieszBandasY16(sz)
% Mismas bandas espaciales, amplitudes y residuo que rieszIncrementoColor.
[~,pind]=buildNewPyr(zeros(sz,'single'));
nb=sum(prod(pind(1:end-1,:),2));
analizar=@descomponer;sintetizar=@(d)reconNewPyr(d,pind);
    function [amp,u,last]=descomponer(im)
        p=rieszDecompose(im);last=nb;
        amp=p.coefficients(:);
        for k=1:numel(p.real)
            a=hypot(p.real{k},hypot(p.x{k},p.y{k}));
            amp(pyrBandIndices(pind,k))=a(:);
        end
        if nargout>=2
            u=ones(size(amp),'single');
            u(1:nb)=p.coefficients(1:nb)./max(amp(1:nb),eps('single'));
        end
    end
end
