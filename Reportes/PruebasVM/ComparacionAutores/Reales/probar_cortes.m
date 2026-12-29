function resultados=probar_cortes
base=fileparts(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));
prev=path; restaurar=onCleanup(@() path(prev));
evm=fullfile(base,'AlgorritmoVM','EVM'); addpath(evm,'-begin');
assert(strcmpi(which('ideal_bandpassing'),fullfile(evm,'ideal_bandpassing.m')));
casos=[1200 24 1.8 3 90 150; 125 25 2.2 3.8 11 19; 250 25 3.3 4.9 33 49;...
    301 29.97 29.97*12/301 29.97*33/301 12 33; 1200 24 1.800001 2.999999 91 149; ...
    1200 24 0 12 0 600; 1200 24 1.801 1.819 91 90];
errores=zeros(height(casos),1);
for j=1:height(casos)
    c=casos(j,:); n=c(1);
    k=unique([0 c(5)+(-1:1) c(6)+(-1:1) floor(n/2)]); k=k(k>=0 & k<=floor(n/2));
    arg=(0:n-1)'*k*2*pi/n;
    x=[cos(arg) sin(arg)];
    ok=k>=c(5) & k<=c(6); expected=x.*[ok ok];
    mono=reshape(x.',[],1,n);
    out=ideal_bandpassing(mono,3,c(3),c(4),c(2));
    assert(isequal(size(out),size(mono)));
    errores(j)=max(abs(reshape(out,[],n).'-expected),[],'all');
    for dim=[1 2 3]
        xx=reshape(x,n,2,[]); xx=permute(xx,circshift(1:3,dim-1));
        yy=ideal_bandpassing(xx,dim,c(3),c(4),c(2));
        assert(isequal(size(yy),size(xx)));
        y=reshape(ipermute(yy,circshift(1:3,dim-1)),size(x));
        errores(j)=max(errores(j),max(abs(y-expected),[],'all'));
    end
end
assert(all(errores<1e-10));
resultados=array2table([casos errores],'VariableNames',{'N','Fs','Inferior_Hz','Superior_Hz',...
    'PrimerBin','UltimoBin','ErrorMaximo'});
disp(resultados); disp('CORTES_OK');
end
