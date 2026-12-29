function rieszFPS(f,fuente,archivos,alphas)
% Preservar los transitorios durante la duración completa incluso con entradas periódicas.
v=VideoReader(char(fuente));
out=cell(size(alphas)); cierres=out;
for k=1:numel(alphas)
    wr=VideoWriter(char(archivos(k)),'Motion JPEG AVI');
    wr.FrameRate=f.fs; wr.Quality=95; open(wr);
    cierres{k}=onCleanup(@() close(wr)); out{k}=wr;
end
for t=1:f.n
    p=rgb2ntsc(im2single(readFrame(v)));
    if t==1
        s=rieszInitialize(p(:,:,1),f.fs,alphas(1),f.baja,f.alta,'Sigma',2);
        [y,s]=rieszProcessAlphas([],s,alphas);
    elseif t==2 || t==floor(f.n/3)
        anterior=s;
        [y,s]=rieszProcessAlphas(p(:,:,1),s,alphas);
        for k=1:numel(alphas)
            anterior.alpha=single(alphas(k));
            prueba=rieszProcessFrame(p(:,:,1),anterior);
            assert(isequal(prueba,y(:,:,k)),'Diferencia con rieszProcessFrame.');
        end
        fprintf('Riesz coincide con el motor en el cuadro %d\n',t);
        clear anterior prueba
    else
        [y,s]=rieszProcessAlphas(p(:,:,1),s,alphas);
    end
    for k=1:numel(alphas)
        p(:,:,1)=y(:,:,k);
        rgb=im2uint8(ntsc2rgb(p));
        if isfield(f,'medirRGB'), f.medirRGB(rgb,alphas(k)); end
        writeVideo(out{k},rgb);
    end
    if mod(t,100)==0, fprintf('Riesz %d/%d, %s\n',t,f.n,string(datetime('now'))); end
end
assert(~hasFrame(v) && s.framesProcessed==f.n);
clear cierres out
end
