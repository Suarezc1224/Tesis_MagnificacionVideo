function revisarOriginales()
% Sólo lectura de los dos originales. Candidatos [x y ancho alto eje] en
% la vista reducida 720 x 405, convertidos a coordenadas nativas.
    for id = [36 42]
        if id==36
            r = [305 227 42 19 2; 323 227 32 19 2; 287 223 34 20 2; ...
                 303 273 49 24 2; 301 295 40 9 2; 187 148 28 24 2; 250 101 60 14 2];
            f0=50;
        else
            r = [585 318 40 30 1; 575 352 23 28 2; 546 346 30 29 2; ...
                 255 270 32 32 1; 256 315 30 24 1; 392 163 85 29 2; ...
                 551 285 32 26 1; 220 268 28 23 1; 565 381 24 10 2; ...
                 633 310 22 26 1; 588 209 40 34 1];
            f0=100;
        end
        r(:,1:4) = round(r(:,1:4)*8/3);
        v=VideoReader(sprintf('Data/Sin_identificar/Grabaciones/Originales_camara/C00%d.MP4',id));
        n=0; P=cell(size(r,1),1);
        while hasFrame(v)
            n=n+1; a=readFrame(v);
            for k=1:size(r,1)
                b=r(k,:); z=double(a(b(2)+(0:b(4)-1),b(1)+(0:b(3)-1),:));
                y=.299*z(:,:,1)+.587*z(:,:,2)+.114*z(:,:,3);
                P{k}(n,:) = reshape(mean(y,b(5)),1,[]);
            end
        end
        fprintf('C00%d n=%d fps=%.3g\n',id,n,v.FrameRate);
        t=(41:n-20)'/1000;
        f=f0+(-14:.1:14);
        for k=1:numel(P)
            p=P{k}(41:end-20,:);
            [d,c]=perfilJin(p);
            a=abs(detrend(d)'*exp(-2i*pi*t*f))*2/numel(t);
            [mx,j]=max(a);
            B=[ones(size(t)),t,sin(2*pi*f(j)*t),cos(2*pi*f(j)*t)];
            er=std(d-B*(B\d),1);
            fprintf('%d [%d %d %d %d %d] contraste %.2f pico %.1f amp %.5f res %.5f snr %.2f brillo %.3f\n', ...
                k,r(k,:),c,f(j),mx,er,20*log10(mx/(sqrt(2)*er)),std(mean(p,2)));
        end
    end
end
