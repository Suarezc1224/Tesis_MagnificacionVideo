function output = vmmRowGdgif(image, radius, regularization)
%VMMROWGDGIF Self-guided row gradient-domain filtering (Yang & Jiang, 2024).
% Real, same-scale reconstructed detail images; odd row window 2*radius+1.
% The discrete odd window and replicate borders are declared adaptations.
    validateattributes(image,{'single','double'},{'2d','real','finite'});
    validateattributes(radius,{'numeric'},{'scalar','integer','positive'});
    validateattributes(regularization,{'numeric'},{'scalar','finite','positive'});
    u=double(image);
    if max(u(:))-min(u(:))<1e-12, output=image; return; end
    radius=double(radius);
    localMean=rowMean(u,radius);
    variance=max(0,rowMean(u.^2,radius)-localMean.^2);
    smallMean=rowMean(u,1);
    smallVariance=max(0,rowMean(u.^2,1)-smallMean.^2);
    chi=sqrt(smallVariance.*variance);
    epsilon=max(1e-12,1e-6*max(chi(:)));
    averageChi=mean(chi(:));
    eta=4/max(averageChi-min(chi(:)),epsilon);
    gamma=1./(1+exp(max(-50,min(50,-eta*(chi-averageChi)))));
    edgeWeight=(chi+epsilon)*mean(1./(chi(:)+epsilon));
    % Yang & Jiang, Eqs. (10)-(11). For self-guidance cov(u,u) = var(u).
    penalty=double(regularization)./edgeWeight;
    a=(variance+penalty.*gamma)./(variance+penalty);
    b=(1-a).*localMean;
    output=cast(rowMean(a,radius).*u+rowMean(b,radius),'like',image);
end

function output=rowMean(image,radius)
    width=size(image,2);
    columns=min(width,max(1,(1-radius):(width+radius)));
    kernel=ones(1,2*radius+1)/(2*radius+1);
    output=conv2(image(:,columns),kernel,'valid');
end
