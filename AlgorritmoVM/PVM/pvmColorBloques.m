function pvmColorBloques(pila,alpha,pasabanda,etapa)
% Igual que pvmIncrementoColor, sin conservar la pirámide de todo el clip.
etapa('Descomposicion');
hw=pila.forma;
levels=max(1,floor(log2(min(hw)))-3);
[filt,idx]=getFilterIDX(getFilters(hw,2.^(0:-1:-levels),4));
% MATLAB R2024a redondea fft2 de un plano de forma distinta a fft2
% multipágina. Procesar parejas y agrupar los tres últimos si n es impar.
ft=@(x) fftshift(fftshift(fft2(x),1),2);
invft=@(x) ifft2(ifftshift(ifftshift(x,1),2));
inicios=1:2:max(1,pila.n-1);
grupo=@(j) j:min(j+1+(j==pila.n-2),pila.n);
F=vmPilaRGB(hw,'single',true,pila.bytes);
D=vmPilaRGB(hw,'single',true,pila.bytes);
for j=inicios
    ids=grupo(j);
    guardar(F,ids,ft(leer(pila,ids)));
end
for k=2:numel(filt)
    iy=idx{k,1}; ix=idx{k,2}; H=single(filt{k});
    senal=vmPilaRGB(size(H),'single',false,pila.bytes);
    residuo=k==numel(filt);
    for j=inicios
        ids=grupo(j);
        etapa('Descomposicion');
        x=leer(F,ids);
        c=invft(x(iy,ix,:).*H);
        if residuo
            guardar(senal,ids,real(c));
        else
            etapa('FaseAmplitud');
            guardar(senal,ids,abs(c));
        end
    end
    etapa('FiltradoTemporal');
    senal.filtrar(pasabanda);
    for j=inicios
        ids=grupo(j);
        etapa('Amplificacion');
        d=alpha*leer(senal,ids);
        if ~residuo
            % Recalcular la banda evita otra pila compleja en disco.
            x=leer(F,ids);
            c=invft(x(iy,ix,:).*H);
            a=abs(c);
            d=2*max(-a,d).*(c./max(a,eps('single')));
        end
        etapa('Reconstruccion');
        detalle=H.*ft(d);
        for l=1:numel(ids), D.sumar(ids(l),iy,ix,detalle(:,:,l)); end
    end
    clear senal
end
for j=inicios
    ids=grupo(j);
    guardar(pila,ids,real(invft(leer(D,ids))));
end
end

function x=leer(volumen,ids)
x=zeros([volumen.forma numel(ids)],'single');
for l=1:numel(ids), x(:,:,l)=volumen.leer(ids(l)); end
end

function guardar(volumen,ids,x)
for l=1:numel(ids), volumen.guardar(ids(l),x(:,:,l)); end
end
