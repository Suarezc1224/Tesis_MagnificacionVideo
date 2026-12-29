function medir1080(ids,alpha)
% Seguimiento nativo y control 8x8 sobre los mismos píxeles tras decodificar.
    d=fullfile(pwd,'Data','resultados','Camara1080');
    base=d;
    if nargin>1 && alpha~=4
        assert(alpha==20 && iscell(ids) && isscalar(ids))
        d=[d '_a20'];
    end
    if nargin==0
        carpetas=dir(fullfile(d,'*')); ids={carpetas([carpetas.isdir]).name};
        ids=setdiff(ids,{'.','..'});
    end
    for i=1:numel(ids)
        id=ids{i}; carpeta=fullfile(d,id);
        f=jsondecode(fileread(fullfile('Data','resultados','CamaraPropia',id,'plan.json')));
        r=f.regiones;
        roi=[f.recorte(1)+8*(r(:,1)-1),f.recorte(2)+8*(r(:,2)-1),8*r(:,3:4)];
        pendientes={};
        for m={'Riesz','EVM','PVM'}
            if isfile(fullfile(carpeta,[m{1} '.json'])) && ~isfile(fullfile(carpeta,[m{1} '_lectura.json']))
                pendientes{end+1}=m{1};
            end
        end
        if isempty(pendientes), continue; end
        plantilla=cell(2,2);
        for nombre=[{'Entrada'} pendientes]
            m=nombre{1};
            series=carpeta;
            if strcmp(m,'Entrada')
                ruta=fullfile(pwd,'Data','Originales','CamaraPropia',f.archivo);
                series=fullfile(base,id);
                if ~strcmp(base,d), assert(isfile(fullfile(series,'Entrada_lectura.json'))); end
            else
                ruta=fullfile(carpeta,[m '.mp4']);
            end
            [y,info]=leer(ruta,f,roi);
            info.regiones1080=roi;
            for k=1:2
                [s,plantilla(:,k)]=estimar(y(:,k),plantilla(:,k),roi(:,4)/(8^(k-1)));
                if k==1, sufijo=''; else, sufijo='_8x8'; end
                p=fullfile(series,[m sufijo '.csv']);
                if ~isfile(p)
                    tmp=[tempname '.csv']; writetable(s,tmp); movefile(tmp,p);
                else
                    previo=readtable(p);
                    assert(height(previo)==f.n && max(abs(previo.x-s.x))<1e-8)
                end
                clear s
            end
            clear y
            marca=fullfile(series,[m '_lectura.json']);
            if ~isfile(marca)
                h=fopen(marca,'w','n','UTF-8'); assert(h>0);
                fprintf(h,'%s',jsonencode(info,'PrettyPrint',true)); fclose(h);
            end
            fprintf('%s %s %s: %d cuadros a %dx%d\n',char(datetime('now')),id,m,info.cuadros,info.ancho,info.alto);
        end
    end
end

function [y,info]=leer(ruta,f,roi)
    v=VideoReader(ruta);
    assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-f.fps)<.2,'Dimensiones o cadencia incorrectas.');
    y=cell(3,2);
    for j=1:3
        pix=prod(roi(j,3:4));
        y{j,1}=zeros(pix,f.n,'single'); y{j,2}=zeros(pix/64,f.n,'single');
    end
    t=0;
    while hasFrame(v)
        imagen=readFrame(v); t=t+1;
        assert(t<=f.n)
        for j=1:3
            r=roi(j,:);
            p=imagen(r(2)+(0:r(4)-1),r(1)+(0:r(3)-1),:);
            y{j,1}(:,t)=luma(single(p));
            q=reshape(p,8,r(4)/8,8,r(3)/8,3);
            z=reshape(uint8(sum(sum(q,1),3)/64),r(4)/8,r(3)/8,3);
            y{j,2}(:,t)=luma(single(z));
        end
    end
    assert(t==f.n,'Número de cuadros decodificados distinto del original.');
    info=struct('cuadros',t,'ancho',v.Width,'alto',v.Height,'fps',v.FrameRate);
end

function y=luma(x)
    y=reshape(.299*x(:,:,1)+.587*x(:,:,2)+.114*x(:,:,3),[],1);
end

function [s,plant]=estimar(pix,plant,alto)
    n=size(pix{1},2); mov=zeros(n,4); pared=mean(pix{3},2,'double');
    pared=pared-mean(pared);
    for j=1:2
        if isempty(plant{j})
            m=mean(pix{j},2,'double');
            [gx,gy]=gradient(reshape(m,alto(j),[]));
            b=[ones(size(m)),m-mean(m)]; g=[gx(:),gy(:)];
            g=g-b*(pinv(b)*g);
            plant{j}=struct('m',m,'proj',-(g'*g+eye(2)*trace(g'*g)*1e-4+eps*eye(2))\g');
        end
    end
    a=zeros(n,5);
    for k=1:16:n
        ix=k:min(k+15,n);
        for j=1:2
            p=double(pix{j}(:,ix));
            mov(ix,2*j-1:2*j)=(plant{j}.proj*(p-plant{j}.m))';
            if j==1
                a(ix,1)=mean(p,1)';
                a(ix,5)=mean(p<=1 | p>=254,1)';
            end
        end
        p=double(pix{3}(:,ix));
        a(ix,2)=mean(p,1)'; z=p-a(ix,2)'-pared;
        a(ix,3)=mean(z.^2,1)';
        if k==1, previo=z(:,1); end
        a(ix,4)=mean(diff([previo z],1,2).^2,1)'/2;
        previo=z(:,end);
    end
    a(1,4)=NaN;
    s=array2table([(1:n)' mov a],'VariableNames', ...
        {'cuadro','x','y','refX','refY','luz','brillo','varFondo','varPaso','extremos'});
end
