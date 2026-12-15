function q = vmmGuidedFilter2D(I, p, radius, epsilon)
%VMMGUIDEDFILTER2D He, Sun y Tang, Guided Image Filtering, guía escalar.
% I: guía; p: imagen a filtrar, puede tener signo. Epsilon se expresa en
% unidades de I al cuadrado. Las ventanas se recortan al borde del cuadro.
    validateattributes(I, {'double','single'}, {'real','finite','nonempty','2d'});
    validateattributes(p, {'double','single'}, {'real','finite','size',size(I)});
    validateattributes(radius, {'numeric'}, {'scalar','real','finite','integer','nonnegative'});
    validateattributes(epsilon, {'numeric'}, {'scalar','real','finite','positive'});
    if radius == 0
        q = p;
        return
    end
    guide = double(I);
    input = double(p);
    [h,w] = size(guide);
    rows = (1:h)';
    cols = 1:w;
    top = max(1,rows-double(radius));
    bottom = min(h,rows+double(radius));
    left = max(1,cols-double(radius));
    right = min(w,cols+double(radius));
    area = (bottom-top+1).*(right-left+1);
    meanI = boxMean(guide);
    meanP = boxMean(input);
    varI = max(0,boxMean(guide.^2)-meanI.^2);
    covIp = boxMean(guide.*input)-meanI.*meanP;
    a = covIp./(varI+double(epsilon));
    b = meanP-a.*meanI;
    q = cast(boxMean(a).*guide+boxMean(b),'like',p);

    function result = boxMean(values)
        integral = zeros(h+1,w+1);
        integral(2:end,2:end) = cumsum(cumsum(values,1),2);
        total = integral(bottom+1,right+1)-integral(top,right+1) ...
              - integral(bottom+1,left)+integral(top,left);
        result = total./area;
    end
end
