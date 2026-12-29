function inspeccionarCamara()
% Preselección de las regiones. Las miniaturas de inspección no son resultados.
    raiz=fullfile('Data','Originales','CamaraPropia');
    destino=fullfile('Data','resultados','CamaraPropia');
    assert(~isfolder(destino));
    mkdir(destino);
    d=dir(fullfile(raiz,'*.mp4'));
    mosaico=zeros(6*198,3*352,3,'uint8');
    fichas=struct([]);
    for k=1:numel(d)
        f=d(k).name;
        v=VideoReader(fullfile(raiz,f));
        fprintf('%s %.6f %.6f\n',f,v.FrameRate,v.Duration);
        n=0;
        muestras=zeros(32*18,1000,'single');
        repetidos=0;
        while hasFrame(v)
            a=readFrame(v);
            n=n+1;
            if n==round(v.FrameRate*v.Duration/2)
                mosaico(floor((k-1)/3)*198+(1:198),mod(k-1,3)*352+(1:352),:)=imresize(a,[198 352]);
            end
            q=a(5:10:end,5:10:end,2);
            muestras(:,n)=reshape(mean(mean(reshape(single(q),6,18,6,32),1),3),[],1);
            if n>1 && isequal(q,prev), repetidos=repetidos+1; end
            prev=q;
        end
        fichas(k).archivo=f;
        fichas(k).fpsMatlab=v.FrameRate;
        fichas(k).n=n;
        fichas(k).igualesMalla=repetidos;
        fichas(k).duracionMatlab=v.Duration;
        fprintf('%d leidos, %d iguales\n',n,repetidos);
        if startsWith(f,'C')
            id=f(1:5);
            if contains(f,'Trim')
                rec.(id)=muestras(:,1:n);
            elseif exist('rec','var') && isfield(rec,id)
                r=rec.(id);
                z=muestras(:,1:n);
                errores=zeros(n-size(r,2)+1,1);
                for j=1:numel(errores)
                    errores(j)=mean((z(:,j-1+(1:size(r,2)))-r).^2,'all');
                end
                [e,orden]=sort(errores);
                t=struct('inicio',orden(1),'rms',sqrt(e(1)),'segundoRms',sqrt(e(2)), ...
                    'cuadros',size(r,2),'ultimo',orden(1)+size(r,2)-1);
                fprintf('%s %s\n',id,jsonencode(t));
                guardar(fullfile(destino,[id '_alineacion.json']),t);
            end
        end
        guardar(fullfile(destino,'lectura.json'),fichas);
    end
    tmp=[tempname '.jpg'];
    imwrite(mosaico,tmp,'Quality',90);
    fprintf('MOSAICO %s\n',tmp);
end

function guardar(p,x)
    h=fopen(p,'w'); fprintf(h,'%s',jsonencode(x,'PrettyPrint',true)); fclose(h);
end
