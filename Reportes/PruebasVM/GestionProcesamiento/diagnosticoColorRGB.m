function diagnosticoColorRGB()
configurar_pruebas_vm('PVM');
for tam={[20 24 49],[24 24 90],[41 53 109]}
    dims=tam{1}; n=dims(3);
    x=reshape(single(.5+.4*sin((1:prod(dims))*.1765)),dims);
    mask=reshape(single(mod(0:n-1,4)==1),1,1,[]);
    ft=@(z) fftshift(fftshift(fft2(z),1),2);
    invft=@(z) ifft2(ifftshift(ifftshift(z,1),2));
    bp=@(z) real(ifft(fft(z-mean(z,3),[],3).*mask,[],3));
    fprintf('Volumen %d x %d x %d\n',dims)
    F=ft(x); diagnosticar(x,ft,'FFT2');
    [filt,idx]=getFilterIDX(getFilters(dims(1:2),[1 .5],4));
    k=2; iy=idx{k,1}; ix=idx{k,2}; H=single(filt{k});
    u=F(iy,ix,:).*H;
    diagnosticar(u,invft,'IFFT2');
    c=invft(u);
    diagnosticar(c,@abs,'ABS');
    diagnosticar(c,@(z) z./max(abs(z),eps('single')),'PHASE');
    a=abs(c); da=bp(a);
    d=2*max(-a,4*da).*(c./max(a,eps('single')));
    diagnosticar(d,ft,'FFT2_COMPLEX');
    for block=[83 50000]
        pila=vmPilaRGB(size(H),'single',false,block*n*4);
        for j=1:n, pila.guardar(j,a(:,:,j)); end
        pila.filtrar(bp); r=zeros(size(a),'single');
        for j=1:n, r(:,:,j)=pila.leer(j); end
        fprintf('Temporal %d dif=%d max=%g\n',block,nnz(r~=da),max(abs(r-da),[],'all'))
        pila=vmPilaRGB(dims(1:2),'single',false,block*n*4);
        for j=1:n, pila.guardar(j,x(:,:,j)); end
        pvmColorBloques(pila,4,bp,@(~) []);
        r=x; for j=1:n, r(:,:,j)=pila.leer(j); end
        y=pvmIncrementoColor(x,4,bp);
        fprintf('Total %d dif=%d max=%g\n',block,nnz(y~=r),max(abs(y-r),[],'all'))
    end
end
end
function diagnosticar(x,f,nombre)
y=f(x); z=y;
for num=[1 2 4 8 16]
    for j=1:num:size(x,3)
        k=j:min(j+num-1,size(x,3));
        z(:,:,k)=f(x(:,:,k));
    end
    fprintf('%s %d dif=%d max=%g\n',nombre,num,nnz(z~=y),max(abs(y-z),[],'all'))
end
end
