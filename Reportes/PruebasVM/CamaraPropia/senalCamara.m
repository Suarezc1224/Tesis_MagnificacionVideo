function [s,plantilla] = senalCamara(rgb,f,plantilla)
% Cuadros RGB8. Fijar la misma derivada espacial de la entrada para toda la terna.
    n=size(rgb,4);
    if nargin<3, plantilla=[]; end
    for j=1:3
        r=f.regiones(j,:);
        pix=single(rgb(r(2)+(0:r(4)-1),r(1)+(0:r(3)-1),:,:));
        y=reshape(double(.299*pix(:,:,1,:)+.587*pix(:,:,2,:)+.114*pix(:,:,3,:)),[],n);
        if j==3
            brillo=mean(y,1)';
            fondo=y-brillo';
            fondo=fondo-mean(fondo,2);
            rms2=mean(fondo.^2,1)';
            paso2=[NaN;mean(diff(fondo,1,2).^2,1)'/2];
            break
        end
        if j==1
            extremos=mean(y<=1 | y>=254,1)';
            luz=mean(y,1)';
        end
        if numel(plantilla)<j
            m=mean(y,2);
            [gx,gy]=gradient(reshape(m,r(4),r(3)));
            b=[ones(size(m)),m-mean(m)];
            g=[gx(:) gy(:)];
            g=g-b*(pinv(b)*g);
            % Regularización para un borde esencialmente unidimensional.
            plantilla(j).proj=-(g'*g+eye(2)*trace(g'*g)*1e-4+eps*eye(2))\g';
            plantilla(j).m=m;
            plantilla(j).grad=sqrt(mean(g.^2,1));
        end
        d=plantilla(j).proj*(y-plantilla(j).m);
        mov(:,2*j-1:2*j)=d';
    end
    s=array2table([(1:n)' mov luz brillo rms2 paso2 extremos], ...
        'VariableNames',{'cuadro','x','y','refX','refY','luz','brillo','varFondo','varPaso','extremos'});
end
