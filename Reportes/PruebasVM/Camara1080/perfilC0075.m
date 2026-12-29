function perfilC0075(id)
% Alineación de perfiles con la geometría relativa definida en C0075.
    if nargin==0, id='C0075'; end
    base=fullfile(pwd,'Data','resultados','Camara1080',id);
    destino=fullfile(pwd,'Data','resultados','Camara1080_a20',id);
    f=jsondecode(fileread(fullfile(pwd,'Data','resultados','CamaraPropia',id,'plan.json')));
    lectura=jsondecode(fileread(fullfile(base,'Entrada_lectura.json')));
    roi=lectura.regiones1080(1,:);
    assert(isequal(roi(3:4),[152 184]) && lectura.cuadros==f.n);
    filas=roi(2)+(60:171); columnas=roi(1)+(0:151);
    salida=fullfile(destino,'perfiles.csv');
    assert(~isfile(salida),'Ya se calcularon los perfiles.');
    archivos={fullfile(pwd,'Data','Originales','CamaraPropia',f.archivo)};
    claves={'Entrada'};
    for a=[4 20]
        if a==4, carpeta=base; else, carpeta=destino; end
        for m={'EVM','PVM','Riesz'}
            if a==4 && ~isfile(fullfile(carpeta,[m{1} '_lectura.json'])), continue; end
            archivos{end+1}=fullfile(carpeta,[m{1} '.mp4']);
            claves{end+1}=sprintf('%s_%d',m{1},a);
        end
    end
    resultado=table((1:f.n)','VariableNames',{'cuadro'});
    ix=21:132; pasos=-18:18;
    for i=1:numel(archivos)
        v=VideoReader(archivos{i});
        assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-lectura.fps)<.1);
        p=zeros(f.n,152);
        for t=1:f.n
            rgb=readFrame(v);
            z=mean(double(rgb(filas,columnas,:)),1);
            p(t,:)=.299*z(:,:,1)+.587*z(:,:,2)+.114*z(:,:,3);
        end
        assert(~hasFrame(v)); clear v
        if i==1
            ref=mean(p(:,ix),1);
            ref=ref-mean(ref);
        end
        coste=zeros(f.n,numel(pasos));
        for j=1:numel(pasos)
            z=p(:,ix+pasos(j));
            coste(:,j)=mean((z-mean(z,2)-ref).^2,2);
        end
        [~,k]=min(coste,[],2);
        x=zeros(f.n,1); residuo=x;
        for t=1:f.n
            j=k(t); x(t)=pasos(j);
            if j>1 && j<numel(pasos)
                c=coste(t,j-1:j+1);
                x(t)=x(t)+.5*(c(1)-c(3))/max(eps,c(1)+c(3)-2*c(2));
            end
            z=interp1(1:152,p(t,:),ix+x(t),'linear');
            residuo(t)=sqrt(mean((z-mean(z)-ref).^2));
        end
        resultado.(['x_' claves{i}])=x;
        resultado.(['error_' claves{i}])=residuo;
        fprintf('%s %s, %d cuadros. Contactos con limite: %d\n',char(datetime('now')),claves{i},f.n,nnz(abs(x)>=18));
    end
    temporal=[tempname '.csv'];
    writetable(resultado,temporal); movefile(temporal,salida);
end
