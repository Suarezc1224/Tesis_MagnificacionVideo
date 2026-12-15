function magnificarColorPiramide(metodo,fuente,salida,alpha,baja,alta,fs)
% Modo offline de color PVM/Riesz. La ganancia alpha se añade a la entrada.
metodo=validatestring(metodo,{'PVM','Riesz'}); configurar_vm(metodo);
validateattributes(alpha,{'numeric'},{'scalar','real','finite','nonnegative'});
assert(isscalar(fs) && isfinite(fs) && 0<baja && baja<alta && alta<fs/2);
v=VideoReader(fuente); hw=[v.Height v.Width]; fps=v.FrameRate;
tam=ceil(hw/4); assert(min(tam)>=10,'Se necesita una imagen mayor para esta pirámide.');
n=0; crom=zeros([tam 2 max(1,round(v.Duration*fps))],'single');
while hasFrame(v)
    n=n+1; yiq=rgb2ntsc(im2single(readFrame(v)));
    crom(:,:,:,n)=imresize(yiq(:,:,2:3),tam,'bilinear','Antialiasing',true);
end
crom=crom(:,:,:,1:n); f=(0:n-1)*fs/n; f=min(f,fs-f);
seleccion=f>=baja-1e-10 & f<=alta+1e-10; assert(any(seleccion),'Banda sin bins.');
% Restar la media antes de la FFT evita amplificar redondeo sobre niveles DC.
pasabanda=@(x) real(ifft(fft(x-mean(x,3),[],3).*reshape(single(seleccion),1,1,n),[],3));
for ch=1:2
    stack=reshape(crom(:,:,ch,:),[tam n]);
    if strcmp(metodo,'PVM')
        cambio=pvmIncrementoColor(stack,alpha,pasabanda);
    else
        cambio=rieszIncrementoColor(stack,alpha,pasabanda);
    end
    crom(:,:,ch,:)=reshape(cambio,[tam 1 n]);
end
v=VideoReader(fuente); destino=java.io.File(char(salida)); tmp=[tempname(char(destino.getAbsoluteFile().getParent())) '.avi'];
inversa=single(inv(rgb2ntsc(eye(3))));
w=VideoWriter(tmp,'Motion JPEG AVI'); w.Quality=95; w.FrameRate=fps; open(w);
cerrar=onCleanup(@() close(w));
for j=1:n
    im=im2single(readFrame(v)); inc=imresize(crom(:,:,:,j),hw,'bilinear');
    delta=reshape(reshape(inc,[],2)*inversa(2:3,:),[hw 3]); assert(all(isfinite(delta),'all'));
    writeVideo(w,im2uint8(im+delta));
end
assert(~hasFrame(v)); clear cerrar; movefile(tmp,salida);
end
