function bytes=vmPlanRGB(mb,estimacion,disco)
% Tamaño del bloque de series, no del proceso completo. Cero = automático.
% Inf conserva el cálculo en RAM. Una cuota finita positiva fuerza el archivo.
validateattributes(mb,{'numeric'},{'real','scalar','nonnegative','nonnan'});
bytes=Inf;
if isinf(mb), return; end
if mb==0
    limite=512*2^20;
    if ispc
        [~,s]=memory;
        limite=min(limite,s.PhysicalMemory.Available/4);
    end
    if estimacion<=limite, return; end
    bytes=max(2^16,min(16*2^20,floor(limite/16)));
else
    bytes=max(1,floor(double(mb)*2^20));
end
if usejava('jvm')
    espacio=double(java.io.File(tempdir).getUsableSpace());
    assert(espacio==0 || disco<espacio,'VM:DiscoRGB', ...
        'Espacio temporal insuficiente. Se estiman %.2f GiB en %s y quedan %.2f GiB.', ...
        disco/2^30,tempdir,espacio/2^30);
end
end
