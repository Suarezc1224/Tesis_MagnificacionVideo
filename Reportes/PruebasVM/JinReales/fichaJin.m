function f=fichaJin(id)
    f.nombre=sprintf('C00%d',id);
    f.fuente=fullfile('Data','Sin_identificar','Grabaciones','Originales_camara',[f.nombre '.MP4']);
    f.fs=1000; f.alpha=2;
    switch id
        case 36
            f.n=324; f.banda=[43.125 56.875];
            f.recorte=[777 577 192 256];
            f.objeto=[813 605 112 51 2];
            f.control=[808 728 131 64 2];
            f.fondo=[851 797 60 16];
        case 42
            f.n=408; f.banda=[93.125 106.875];
            f.recorte=[1545 537 224 384];
            f.objeto=[1568 557 107 91 1];
            f.control=[1688 827 59 69 1];
            f.fondo=[1672 779 41 36];
    end
end
