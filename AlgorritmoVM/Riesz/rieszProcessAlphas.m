function [out,state]=rieszProcessAlphas(frame,state,alphas)
% Misma secuencia causal para varias ganancias de fase. [] emite el primer cuadro.
% El estado se inicializa con rieszInitialize. Solo la síntesis depende de alpha.
if isempty(frame)
    assert(state.framesProcessed==1);
    p=state.previous;
    out=repmat(reconNewPyr(p.coefficients,p.sizes),1,1,numel(alphas));
    return
end
validateattributes(frame,{'single','double'},{'2d','real','finite','size',state.frameSize});
validateattributes(alphas,{'numeric'},{'vector','finite','real','nonnegative'});
p=rieszDecompose(frame);
coef=repmat(p.coefficients(:),1,numel(alphas));
for k=state.levels
    [dx,dy,a]=rieszPhaseDifference(p.real{k},p.x{k},p.y{k}, ...
        state.previous.real{k},state.previous.x{k},state.previous.y{k});
    state.phaseX{k}=state.phaseX{k}+dx;
    state.phaseY{k}=state.phaseY{k}+dy;
    [fx,state.zX{k}]=rieszTemporalFilter(state.phaseX{k},state.zX{k},state.b,state.a);
    [fy,state.zY{k}]=rieszTemporalFilter(state.phaseY{k},state.zY{k},state.b,state.a);
    fx=rieszWeightedBlur(fx,a,state.kernel);
    fy=rieszWeightedBlur(fy,a,state.kernel);
    ids=pyrBandIndices(p.sizes,k);
    for j=1:numel(alphas)
        alpha=single(alphas(j));
        band=rieszShiftReal(p.real{k},p.x{k},p.y{k},alpha.*fx,alpha.*fy);
        coef(ids,j)=band(:);
    end
end
out=zeros([state.frameSize numel(alphas)],'single');
for j=1:numel(alphas), out(:,:,j)=reconNewPyr(coef(:,j),p.sizes); end
state.previous=p;
state.framesProcessed=state.framesProcessed+1;
end
