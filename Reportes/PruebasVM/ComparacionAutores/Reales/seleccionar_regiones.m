function candidatos=seleccionar_regiones
base=fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));
candidatos=table;
for id=["1977","2009"]
    v=VideoReader(fullfile(base,'Data','Originales','CAMELOT',"MVI_"+id+"_10s.avi"));
    fprintf('%s %dx%d %.6g fps %d cuadros\n',id,v.Width,v.Height,v.FrameRate,v.NumFrames);
    assert(v.FrameRate==25 && v.NumFrames==250);
    y=zeros(v.Height,v.Width,250,'uint8');
    for k=1:250, y(:,:,k)=rgb2gray(readFrame(v)); end
    f0=3; if id=="2009",f0=4.1; end
    f=(0:124)'/10; banda=abs(f-f0)<=.800001;
    lista=[];
    for row=17:32:size(y,1)-79
        for col=17:32:size(y,2)-79
            a=y(row:row+63,col:col+63,:);
            grad=diff(mean(single(a),3),1,1); contraste=std(grad(:));
            if contraste<4, continue; end
            [s,q,lim]=senal_vertical(a);
            if q<.65 || lim>0, continue; end
            A=abs(fft(detrend(s)))*2/250; A=A(1:125);
            [pico,i]=max(A.*banda); fraccion=sum(A(banda).^2)/max(eps,sum(A(2:end).^2));
            peso=pico*sqrt(fraccion)*q*min(1,contraste/12);
            lista(end+1,:)=[row col f(i) pico fraccion q contraste peso]; %#ok<AGROW>
        end
    end
    lista=sortrows(lista,-8); assert(~isempty(lista));
    reg=array2table(lista(1:min(4,end),:),'VariableNames',{'Fila','Col','Hz','A_px','Fraccion','MinCorr','Contraste','Puntaje'});
    reg.ID=repmat(id,height(reg),1); disp(reg);
    if isempty(candidatos), candidatos=reg; else, candidatos=[candidatos;reg]; end
end
for id=["05","11"]
    v=VideoReader(fullfile(base,'Data','Originales','UBFC-rPPG',"UBFC_"+id+"_15s.avi"));
    fprintf('UBFC %s %dx%d %.8f fps %d cuadros\n',id,v.Width,v.Height,v.FrameRate,v.NumFrames);
end
disp('ROI_OK')
end
