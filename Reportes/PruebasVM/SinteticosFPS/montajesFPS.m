function montajesFPS(ids,alphas,esControl)
% Montajes de los cuatro sintéticos. Ejecutar desde la raíz de la tesis.
if nargin<1 || isempty(ids), ids=["O01","O02","O05","O06"]; end
if nargin<2 || isempty(alphas), alphas=[5 10 20]; end
if nargin<3, esControl=false; end
assert(islogical(esControl) && isscalar(esControl));
assert(all(ismember(ids,["O01","O02","O05","O06"])) && all(ismember(alphas,[5 10 20])));
coleccion="SinteticosFPS";
if esControl, coleccion="SinteticosFPSControl"; end
base=fullfile(pwd,'Data','ComparacionFPS',coleccion);
destino=fullfile(base,'Comparativos');
t=readtable(fullfile(base,'metricas.csv'),'TextType','string');
assert(height(t)==72 && numel(unique(t.video))==72 && numel(unique(t.origen))==8);
assert(all(startsWith(t.video,"resultados/"+coleccion+"/") & endsWith(t.video,".avi")));
if esControl
    assert(all(t.origen=="Originales/Sinteticos/FPSControl/"+t.escena+"_"+string(t.fps)+"fps.mj2"));
end
if ~isfolder(destino), mkdir(destino); end
fprintf('Colección %s, MATLAB %s\n',coleccion,version('-release'));
for id=ids
    for a=alphas
        nombre=sprintf('%s_a%02d',id,a);
        mp4=fullfile(destino,[nombre '.mp4']);
        marca=fullfile(destino,[nombre '.json']);
        f=t(startsWith(t.escena,id+"_") & t.alpha==a,:);
        assert(height(f)==6 && all(f.sin_seguimiento==0));
        [rutas,medidas]=fuentes(f);
        if isfile(marca)
            r=jsondecode(fileread(marca)); info=dir(mp4);
            assert(isfile(mp4) && r.bytes==info.bytes && r.alpha==a && string(r.escena)==id);
            if esControl
                % jsondecode puede devolver una celda por fila de la matriz de rutas.
                nombres=r.fuentes;
                if iscell(nombres) && numel(nombres)==2 && iscell(nombres{1})
                    nombres=[reshape(nombres{1},1,4);reshape(nombres{2},1,4)];
                end
                assert(string(r.coleccion)==coleccion && isequal(string(nombres),rutas));
            end
            continue
        end
        assert(~isfile(mp4),'Revisar MP4 existente sin marca: %s',mp4);
        fprintf('%s inicio %s\n',nombre,string(datetime('now')));
        ticMontaje=tic;
        temporal=[tempname(char(destino)) '.mp4'];
        [ref,comunes]=escribir(id,a,rutas,medidas,temporal,esControl);
        control=validar(temporal,ref);
        clear ref
        control.escena=id; control.alpha=a;
        control.fuentes=rutas;
        if esControl
            control.coleccion=coleccion;
            control.coincidencias_originales=comunes;
            control.amplitudes=medidas(:,:,1);
            control.ganancias=medidas(:,:,2);
        end
        control.segundos_trabajo=toc(ticMontaje);
        assert(~isfile(mp4) && ~isfile(marca));
        movefile(temporal,mp4);
        info=dir(mp4); control.bytes=info.bytes;
        fid=fopen(marca,'w','n','UTF-8'); assert(fid>0);
        fprintf(fid,'%s\n',jsonencode(control)); fclose(fid);
        fprintf('VERIFICADO %s, %d cuadros, RMS máximo %.3f, %.1f s\n',nombre, ...
            control.cuadros,max(control.rms_max_panel,[],'all'),control.segundos_trabajo);
    end
end
end

function [rutas,datos]=fuentes(f)
datos=zeros(2,4,2); rutas=strings(2,4); orden=["EVM","PVM","Riesz"];
for i=1:2
    fs=30+970*(i-1);
    sub=f(f.fps==fs,:);
    assert(height(sub)==3 && isscalar(unique(sub.origen)) && all(sub.cuadros==fs*10));
    rutas(i,1)=sub.origen(1);
    datos(i,1,:)=[sub.entrada(1) 1];
    for j=1:3
        r=sub(sub.metodo==orden(j),:);
        assert(height(r)==1 && r.entrada==datos(i,1,1));
        rutas(i,j+1)=r.video;
        datos(i,j+1,:)=[r.salida r.ganancia];
    end
end
assert(numel(unique(rutas))==8);
end

function [ref,comunes]=escribir(id,a,rutas,datos,archivo,esControl)
comunes=[0 0];
esMov=ismember(id,["O01","O02"]);
if esMov, n=500; cero=200.5; margen=.06;
elseif id=="O05", n=834; cero=171; margen=3;
else, n=834; cero=170; margen=3;
end
origen=cell(2,4);
for i=1:2
    fs=30+970*(i-1);
    for j=1:4
        v=VideoReader(char(fullfile(pwd,'Data',rutas(i,j))));
        assert(v.Width==400 && v.Height==400 && abs(v.FrameRate-fs)<.001 && abs(v.Duration*fs-10*fs)<.51);
        origen{i,j}=v;
    end
end
ms=5000+(0:n-1);
indices=[0:299 floor(30*ms/1000);round(1000*(0:299)/30) ms];
N=size(indices,2);
assert(all(indices(:,301)==[150;5000]) && max(abs(indices(1,1:300)*1000-indices(2,1:300)*30))<=10);
% Malla fija en el área de imagen, excluye la franja del trazo.
ix=7:20:395; iy=4:16:309;
ref=zeros(numel(iy),numel(ix),3,2,4,N,'uint8');
tintas=uint8([255 194 108;87 223 204]);
limite=1.25*max(datos(:,:,1),[],1)+margen;
muestras=cell(2,4);
valor=zeros(2,4);
escritor=VideoWriter(archivo,'MPEG-4');
escritor.FrameRate=30; escritor.Quality=100; open(escritor);
cerrar=onCleanup(@() close(escritor));
for k=1:N
    lento=k>300;
    if k==1 || k==301
        [lienzo,digitos]=rotulosFPS(id,a,datos,lento,esControl);
        ultimo=nan(2,1);
        if lento
            trazos=cell(2,4);
            fondo=repmat(reshape(uint8([19 34 46]),1,1,3),78,376,1);
            fondo(39:40,:,:)=repmat(reshape(uint8([67 84 98]),1,1,3),2,376,1);
            fondo(:,[95 188 282],:)=repmat(reshape(uint8([52 70 85]),1,1,3),78,3,1);
            for l=1:8, trazos{l}=fondo; end
            anterior=nan(2,4);
        end
    end
    if lento, av=(k-300)/n; else, av=k/300; end
    linea=round(av*1920);
    lienzo(87:90,1:linea,:)=repmat(reshape(uint8([87 223 204]),1,1,3),4,linea,1);
    for i=1:2
        y=144+(i-1)*470;
        indice=indices(i,k);
        cambia=indice~=ultimo(i);
        if cambia
            cifras=sprintf('%04d',indice)-'0'+1;
            for d=1:4
                lienzo(y+(250:288),79+(d-1)*24+(1:24),:)=digitos(:,:,:,cifras(d));
            end
        end
        for j=1:4
            x=224+(j-1)*420;
            if cambia
                img=read(origen{i,j},indice+1);
                assert(isequal(size(img),[400 400 3]) && isa(img,'uint8'));
                if esControl && j==1
                    if i==1
                        original30=img;
                    elseif indices(1,k)*1000==indice*30
                        assert(isequal(original30,img),'Desajuste de originales en el cuadro %d',k);
                        comunes(1+lento)=comunes(1+lento)+1;
                    end
                end
                lienzo(y+(1:400),x+(1:400),:)=img;
                muestras{i,j}=img(iy,ix,:);
                if lento, valor(i,j)=observar(img,id); end
            end
            ref(:,:,:,i,j,k)=muestras{i,j};
            if lento
                t=trazos{i,j};
                p=2+round((k-301)*372/(n-1));
                q=max(3,min(76,round(39.5-34*(valor(i,j)-cero)/limite(j))));
                if k==301, prev=q; prevp=p; else, prev=anterior(i,j); prevp=2+round((k-302)*372/(n-1)); end
                % Mantener el escalón de la señal muestreada.
                for c=1:3
                    t(prev-1:prev+1,prevp:p,c)=tintas(i,c);
                    t(min(q,prev)-1:max(q,prev)+1,p-1:p+1,c)=tintas(i,c);
                end
                anterior(i,j)=q;
                trazos{i,j}=t;
                t(q-2:q+2,p-1:p+1,:)=255;
                lienzo(y+(312:389),x+(13:388),:)=t;
            end
        end
        ultimo(i)=indice;
    end
    writeVideo(escritor,lienzo);
    if mod(k,100)==0 || k==N, fprintf('%s a%d %d/%d %s\n',id,a,k,N,string(datetime('now'))); end
end
clear cerrar
if esControl, assert(isequal(comunes,[100 ceil(n/100)])); end
end

function s=observar(frame,id)
switch id
    case "O05", s=mean(frame(190:210,190:210,1),'all'); return
    case "O06", s=mean(frame(190:210,190:210,3),'all'); return
    case "O01", p=mean(double(frame(196:205,:,1)),1);
    case "O02", p=mean(double(frame(:,196:205,1)),2)';
end
nivel=(mean(p(30:60))+mean(p(190:210)))/2;
i=find(p>=nivel,1,'first'); j=find(p>=nivel,1,'last');
s=(i-1+(nivel-p(i-1))/(p(i)-p(i-1))+j+(nivel-p(j))/(p(j+1)-p(j)))/2;
end

function r=validar(path,ref)
v=VideoReader(path); N=size(ref,6);
assert(v.Width==1920 && v.Height==1080 && abs(v.FrameRate-30)<.001 && abs(v.Duration*30-N)<.5);
err=zeros(2,4,N);
for k=1:N
    assert(hasFrame(v)); z=readFrame(v);
    for i=1:2
        for j=1:4
            a=z(144+(i-1)*470+(4:16:309),224+(j-1)*420+(7:20:395),:);
            dif=double(a)-double(ref(:,:,:,i,j,k));
            err(i,j,k)=sqrt(mean(dif.^2,'all'));
        end
    end
end
assert(~hasFrame(v));
fprintf('Error RMS máximo en malla RGB8 %.3f\n',max(err,[],'all'));
assert(max(err,[],'all')<=8,'Revisar la codificación MP4.');
r=struct('ancho',v.Width,'alto',v.Height,'fps',v.FrameRate,'cuadros',N, ...
    'normal',300,'lento',N-300,'duracion_s',v.Duration, ...
    'rms_max_panel',max(err,[],3),'rms_medio_panel',mean(err,3));
end
