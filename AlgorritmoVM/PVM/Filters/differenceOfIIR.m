function delta = differenceOfIIR(delta, rl, rh)
    % fl/fh arrive as fractions of fs. Map each to an exact discrete -3 dB pole.
    d = 1-cos(2*pi*[rl rh]);
    rates = sqrt(d.^2+2*d)-d;
    rl = rates(1); rh = rates(2);
    timeDimension = 3;
    len = size(delta, timeDimension);
    lowpass1 = delta(:,:,1);
    lowpass2 = lowpass1;    
    delta(:,:,1) = 0;
    for i = 2:len       
        lowpass1 = (1-rh)*lowpass1 + rh*delta(:,:,i);
        lowpass2 = (1-rl)*lowpass2 + rl*delta(:,:,i);
        delta(:,:,i) = lowpass1-lowpass2;   
    end
end

