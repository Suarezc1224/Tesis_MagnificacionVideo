function testGuidedFilter2D()
% Compara el filtro con ajustes locales explícitos en ventanas solapadas.
    [x,y] = meshgrid(1:7,1:5);
    guide = (x>=4) + y/20;
    p = single(sin(x)+cos(2*y));
    for r = [0 1 2 10]
        q = vmmGuidedFilter2D(guide,p,r,0.01);
        total = zeros(size(p));
        count = zeros(size(p));
        for i=1:size(p,1)
            for j=1:size(p,2)
                rows = max(1,i-r):min(size(p,1),i+r);
                cols = max(1,j-r):min(size(p,2),j+r);
                g = guide(rows,cols);
                v = double(p(rows,cols));
                design = [g(:),ones(numel(g),1)];
                coeff = (design'*design+diag([numel(g)*0.01,0])) \ (design'*v(:));
                total(rows,cols) = total(rows,cols)+coeff(1)*g+coeff(2);
                count(rows,cols) = count(rows,cols)+1;
            end
        end
        assert(isa(q,'single') && max(abs(double(q)-total./count),[],'all')<1e-6);
    end
    assert(isequal(vmmGuidedFilter2D(guide,ones(size(p)),2,0.01),ones(size(p))));
end
