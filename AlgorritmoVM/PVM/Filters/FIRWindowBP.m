function delta = FIRWindowBP(delta, fl, fh)
%FIRWINDOWBP Zero-phase periodic FIR, cutoffs are fractions of capture fs.
% Odd kernel length avoids dropping one coefficient and preserves symmetry.
    len=size(delta,3);
    if len<3, error('VMM:FIRLength','Se necesitan al menos tres cuadros.'); end
    order=2*floor((len-1)/2);
    coefficients=fir1(order,2*[fl fh],hamming(order+1));
    radius=order/2;
    kernel=zeros(1,len); kernel(mod(-radius:radius,len)+1)=coefficients;
    response=reshape(fft(kernel),1,1,len);
    for row=1:size(delta,1)
        delta(row,:,:)=real(ifft(fft(delta(row,:,:),[],3).*response,[],3));
    end
end
