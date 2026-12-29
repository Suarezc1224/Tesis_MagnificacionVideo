function colorFPS(f,fuente,archivos,alphas,metodo)
% El ideal sobre un número entero de periodos selecciona los mismos armónicos.
n=f.periodo; total=f.n;
u=single(cos((0:n-1)'*0.321)+sin(2*pi*f.f0*(0:n-1)'/f.fs));
y=ideal(u,f);
z=ideal(repmat(u,total/n,1),f);
assert(max(abs(z-repmat(y,total/n,1)))<1e-5);
op=struct('channels',char(f.modo),'filter','Ideal','MemoriaMB',12);
if n<total, op.PeriodoVerificado=n; end
for j=1:numel(alphas)
    if isfield(f,'medirRGB'), op.observarRGB=@(rgb) f.medirRGB(rgb,alphas(j)); end
    fprintf('Color %s %s a%d, %d cuadros del periodo, %s\n',metodo,f.modo,alphas(j),n,string(datetime('now')));
    magnificarColorPiramide(char(metodo),char(fuente),char(archivos(j)),alphas(j), ...
        f.baja,f.alta,f.fs,[],op);
end
end

function y=ideal(x,f)
freq=(0:numel(x)-1)'*f.fs/numel(x);
freq=min(freq,f.fs-freq);
b=freq>=f.baja-1e-10 & freq<=f.alta+1e-10;
y=real(ifft(fft(x-mean(x)).*single(b)));
end
