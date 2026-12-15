function [displacement, rmse, atLimit] = vmmRegisterTranslation(template, frame, axisName, maxShift, initial)
%VMMREGISTERTRANSLATION Photometric translation fit with signed displacement.
% frame(x+d) ~= gain*template(x)+offset. An axial fit avoids the aperture
% ambiguity of estimating two components from a single straight edge.
    if nargin<5, initial=0; end
    template=double(template); frame=double(frame);
    if ~isequal(size(template),size(frame)) || min(size(frame))<12
        error('VMM:RegistrationSize','ROI y plantilla deben coincidir y medir al menos 12 x 12.');
    end
    validateattributes(maxShift,{'numeric'},{'scalar','finite','positive'});
    margin=ceil(maxShift)+2;
    if min(size(frame))<=2*margin+4
        error('VMM:SmallROI','Amplie la ROI o reduzca el desplazamiento maximo.');
    end
    [x,y]=meshgrid(1+margin:size(frame,2)-margin,1+margin:size(frame,1)-margin);
    reference=template(1+margin:end-margin,1+margin:end-margin);
    [gx,gy]=gradient(frame);
    if strcmpi(axisName,'X'), derivative=gx; else, derivative=gy; end
    if mean(derivative(:).^2)<1e-10 || std(reference(:))<1e-5
        error('VMM:Texture','La ROI no tiene contraste suficiente en el eje elegido.');
    end
    displacement=max(-maxShift,min(maxShift,initial)); gain=1; offset=0;
    for iteration=1:25
        xx=x; yy=y;
        if strcmpi(axisName,'X'), xx=xx+displacement; else, yy=yy+displacement; end
        sample=interp2(frame,xx,yy,'linear');
        gradientSample=interp2(derivative,xx,yy,'linear');
        errorImage=sample-gain*reference-offset;
        jacobian=[gradientSample(:),-reference(:),-ones(numel(reference),1)];
        if rcond(jacobian'*jacobian)<1e-12
            error('VMM:Aperture','El ajuste es ambiguo; seleccione otra ROI o eje.');
        end
        step=-(jacobian\errorImage(:));
        updated=max(-maxShift,min(maxShift,displacement+max(-1,min(1,step(1)))));
        gain=gain+step(2); offset=offset+step(3);
        change=updated-displacement; displacement=updated;
        if abs(change)<1e-5, break; end
    end
    xx=x; yy=y;
    if strcmpi(axisName,'X'), xx=xx+displacement; else, yy=yy+displacement; end
    errorImage=interp2(frame,xx,yy,'linear')-gain*reference-offset;
    rmse=sqrt(mean(errorImage(:).^2));
    atLimit=abs(displacement)>=maxShift-1e-3;
end
