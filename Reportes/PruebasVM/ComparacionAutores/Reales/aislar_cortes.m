function t=aislar_cortes(destino)
% Efecto exclusivo de la máscara sobre las pilas Y, antes de amplificar.
aqui=fileparts(mfilename('fullpath')); if nargin<1, destino=aqui; end
csv=fullfile(destino,'cortes.csv'); assert(~isfile(csv));
raiz=fileparts(fileparts(fileparts(fileparts(aqui))));
prev=path; restaurar=onCleanup(@() path(prev));
addpath(fullfile(raiz,'AlgorritmoVM','interfaz_y_evaluacion'));
configurar_vm('EVM'); t=table;
for id=["1977","2009"]
    if id=="1977", row=113; col=273; lo=2.2; hi=3.8;
    else, row=145; col=49; lo=3.3; hi=4.9; end
    v=VideoReader(fullfile(raiz,'Data','Originales','CAMELOT',"MVI_"+id+"_10s.avi"));
    n=v.NumFrames; fs=v.FrameRate; assert(n==250 && fs==25);
    for j=1:n
        im=readFrame(v); yiq=rgb2ntsc(im2double(im(row-16:row+79,col-16:col+79,:)));
        [p,ind]=buildLpyr(yiq(:,:,1),'auto');
        if j==1
            idx=prod(ind(1,:))+1:numel(p)-prod(ind(end,:));
            x=zeros(numel(idx),1,n);
        end
        x(:,1,j)=p(idx);
    end
    % Expresión anterior de la tesis, no la máscara del MIT.
    f=(0:n-1)/n*fs; f=min(f,fs-f);
    vieja=f>=lo & f<=hi;
    y0=real(ifft(fft(x,[],3).*reshape(vieja,1,1,[]),[],3));
    y1=ideal_bandpassing(x,3,lo,hi,fs);
    % La ruta de video filtra tres canales. Verificar que el cambio de
    % permutación para una sola componente conserva su salida multicanal.
    color=repmat(x,1,3,1);
    multi=ideal_bandpassing(color,3,lo,hi,fs);
    assert(isequal(multi(:,1,:),y1));
    previo=shiftdim(color,2);
    k=round([lo hi]*n/fs);
    nueva=min(0:n-1,n:-1:1)>=k(1) & min(0:n-1,n:-1:1)<=k(2);
    oldShape=real(ifft(fft(previo,[],1).*nueva(:),[],1));
    assert(isequal(multi,shiftdim(oldShape,1)));
    yref=real(ifft(fft(x,[],3).*reshape(nueva,1,1,[]),[],3));
    assert(max(abs(y1-yref),[],'all')<1e-12);
    anterior=(vieja(k+1)+vieja(n-k+1))/2;
    cambios=strjoin(string(find(nueva~=vieja)-1),' ');
    if isempty(cambios) || strlength(cambios)==0, cambios="ninguno"; end
    fila=table(id,lo,hi,anterior(1),anterior(2),cambios,100*norm(y1(:)-y0(:))/norm(y1(:)), ...
        'VariableNames',{'ID','Inferior_Hz','Superior_Hz','TransmisionPreLow','TransmisionPreHigh','BinsCambiados','CambioNorma_pct'});
    if isempty(t),t=fila;else,t=[t;fila];end
end
disp(t); writetable(t,csv); disp('MASCARA_REAL_OK');
end
