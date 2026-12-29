function pruebas=probarGestionY16()
% Prueba pequeña, determinista. No lee ni escribe en Data.
previo=path;restaurar=onCleanup(@()path(previo));
raiz=configurar_pruebas_vm();
for s={'vmmMagnificarY16','blurDnClr','pvmBandasY16','rieszBandasY16'}
    configurar_vm('EVM');disp(which(s{1},'-all'));
    assert(startsWith(which(s{1}),[raiz filesep],'IgnoreCase',true));
end
carpeta=matlab.unittest.fixtures.TemporaryFolderFixture;
setup(carpeta);fin=onCleanup(@()teardown(carpeta));
h=48;w=64;n=17;k=3;aa=[0 5 30];
[y,x,t]=ndgrid(1:h,1:w,0:n-1);
datos=round(300*sin(.2*x+.3*y)+(.2*x+9).*cos(2*pi*t*k/n+.1*y)+mod(x.*y.*t,7));
pruebas=0;
for tipo=["int16" "uint16"]
    u=cast(datos+40000*(tipo=="uint16"),tipo);
    raw=fullfile(carpeta.Folder,tipo+".raw");
    f=fopen(raw,'w','ieee-le');assert(f>=0)
    assert(fwrite(f,permute(u,[2 1 3]),tipo)==numel(u));fclose(f);
    fuente=fuenteRawY16(raw,h,w,tipo);
    for m=["EVM","PVM","Riesz"]
        for l=1:3
            ref=zeros(h,w,n,'single');
            [z0,x0]=vmmMagnificarY16(m,u,k,l,aa,@original,3);
            for b=[1 6 25]
                prueba=zeros(h,w,n,'single');
                p=fullfile(carpeta.Folder,sprintf('%s_%s_%d_%d.raw',tipo,m,l,b));
                [z,q,info]=procesarBloquesY16(fuente,m,k,l,aa,Bloque=b,Indice=3,Salida=p,Emitir=@recibir);
                assert(isequal(q,x0)&&isequal(z,z0)&&isequal(prueba,ref));
                assert(isequal(z(:,:,1),single(x0))&&info.emitidos==n&&info.saturados==0);
                assert(info.bytesBloque==2*h*w*min(n,b)&&info.ultimoBloque==mod(n-1,b)+1);
                f=fopen(p,'r','ieee-le');v=fread(f,Inf,['*' char(tipo)]);fclose(f);
                assert(isequal(permute(reshape(v,w,h,n),[2 1 3]),cast(ref,tipo)));
                pruebas=pruebas+1;
            end
        end
    end
end
fprintf('%d pruebas exactas, incluida relectura RAW.\n',pruebas);
    function original(i,v)
        ref(:,:,i)=v;
    end
    function recibir(i,v)
        prueba(:,:,i)=v;
    end
end
